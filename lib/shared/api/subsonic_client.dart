import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:jewelcase/shared/api/server_credentials.dart';
import 'package:jewelcase/shared/api/subsonic_exception.dart';
import 'package:jewelcase/shared/models/album.dart';
import 'package:jewelcase/shared/models/album_sort.dart';
import 'package:jewelcase/shared/models/artist.dart';
import 'package:jewelcase/shared/models/artist_info.dart';
import 'package:jewelcase/shared/models/json.dart';
import 'package:jewelcase/shared/models/music_folder.dart';
import 'package:jewelcase/shared/models/playlist.dart';
import 'package:jewelcase/shared/models/search_results.dart';
import 'package:jewelcase/shared/models/song.dart';

/// A thin, stateless wrapper over the Subsonic REST API.
class SubsonicClient {
  SubsonicClient(this.credentials, {http.Client? httpClient}) : _http = httpClient ?? http.Client();

  static const _apiVersion = '1.16.1';
  static const _clientName = 'Jewelcase';
  static const _timeout = Duration(seconds: 20);

  /// Cover sizes requested from the server. Snapping every request to one of
  /// these means a cover is resized, downloaded and cached at most 3 times.
  static const coverSizes = [150, 400, 800];

  static int coverSizeFor(num pixels) => coverSizes.firstWhere((s) => pixels <= s, orElse: () => coverSizes.last);

  final ServerCredentials credentials;
  final http.Client _http;

  Map<String, String> get _authParams => {
    'u': credentials.username,
    't': credentials.token,
    's': credentials.salt,
    'v': _apiVersion,
    'c': _clientName,
    'f': 'json',
  };

  Uri _uri(String endpoint, [Map<String, Object?> params = const {}]) {
    final query = <String, dynamic>{..._authParams};
    params.forEach((key, value) {
      if (value == null) return;
      query[key] = value is Iterable ? value.map((e) => '$e').toList() : '$value';
    });
    return Uri.parse('${credentials.baseUrl}/rest/$endpoint').replace(queryParameters: query);
  }

  Future<Json> _get(String endpoint, [Map<String, Object?> params = const {}]) async {
    final http.Response res;
    try {
      res = await _http.get(_uri(endpoint, params)).timeout(_timeout);
    } on TimeoutException {
      throw SubsonicException('The server took too long to respond');
    } on http.ClientException catch (e) {
      // Not `$e`: its toString includes the request URL, which carries the auth token.
      throw SubsonicException('Could not reach the server (${e.message})');
    } on Exception {
      throw SubsonicException('Could not reach the server');
    }
    if (res.statusCode != 200) {
      throw SubsonicException('Server responded with HTTP ${res.statusCode}');
    }
    final Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(res.bodyBytes));
    } on FormatException {
      throw SubsonicException('That does not look like a Navidrome/Subsonic server');
    }
    final body = decoded is Map ? decoded['subsonic-response'] : null;
    if (body is! Map) throw SubsonicException('Unexpected response from server');
    if (body['status'] != 'ok') {
      final err = body['error'] as Map?;
      throw SubsonicException(err?['message']?.toString() ?? 'Request failed', code: (err?['code'] as num?)?.toInt());
    }
    return body.cast<String, dynamic>();
  }

  /// The objects at `response[outer][inner]`, the shape of every list.
  Future<List<T>> _list<T>(
    T Function(Json) parse,
    String endpoint,
    String outer,
    String inner, [
    Map<String, Object?> params = const {},
  ]) async {
    final r = await _get(endpoint, params);
    return jsonList((r[outer] as Map?)?[inner]).map(parse).toList();
  }

  /// The object at `response[key]`, or an empty one.
  Future<T> _object<T>(T Function(Json) parse, String endpoint, String key, Map<String, Object?> params) async {
    final r = await _get(endpoint, params);
    return parse((r[key] as Json?) ?? const {});
  }

  // ---- URLs -------------------------------------------------------------

  /// Every song in the queue needs one, so the shared part (the auth
  /// params) is encoded once: a whole-library queue builds thousands.
  late final _streamBase = _uri('stream');

  Uri streamUrl(String songId) =>
      _streamBase.replace(query: '${_streamBase.query}&id=${Uri.encodeQueryComponent(songId)}');

  /// Cover art URL for at least [size] pixels, snapped to [coverSizes]. Stable
  /// for a given session (fixed salt), so it is safe to use for image caching
  /// together with [coverCacheKey].
  String coverUrl(String coverArtId, {num size = 400}) =>
      _uri('getCoverArt', {'id': coverArtId, 'size': coverSizeFor(size)}).toString();

  String coverCacheKey(String coverArtId, num size) => '${credentials.baseUrl}|$coverArtId|${coverSizeFor(size)}';

  // ---- System -----------------------------------------------------------

  Future<void> ping() => _get('ping');

  Future<List<MusicFolder>> getMusicFolders() =>
      _list(MusicFolder.fromJson, 'getMusicFolders', 'musicFolders', 'musicFolder');

  // ---- Browsing ---------------------------------------------------------
  //
  // `musicFolderId` limits results to one library; `null` means all of them.

  Future<List<Album>> getAlbumList(AlbumSort sort, {int size = 40, int offset = 0, String? musicFolderId}) =>
      _albumList({
        'type': sort.apiValue,
        // A reversed range makes Navidrome list newest years first.
        if (sort == AlbumSort.byYear) ...{'fromYear': 9999, 'toYear': 0},
        'size': size,
        'offset': offset,
        'musicFolderId': musicFolderId,
      });

  /// One page of the albums tagged [genre].
  Future<List<Album>> getAlbumsByGenre(String genre, {int size = 40, int offset = 0, String? musicFolderId}) =>
      _albumList({'type': 'byGenre', 'genre': genre, 'size': size, 'offset': offset, 'musicFolderId': musicFolderId});

  Future<List<Album>> _albumList(Map<String, Object?> params) =>
      _list(Album.fromJson, 'getAlbumList2', 'albumList2', 'album', params);

  /// Every album, in pages of [pageSize] (Navidrome's maximum), sorted by
  /// name so pages don't overlap.
  Future<List<Album>> getAllAlbums({String? musicFolderId, int pageSize = 500}) async {
    final albums = <Album>[];
    while (true) {
      final page = await getAlbumList(
        AlbumSort.alphabeticalByName,
        size: pageSize,
        offset: albums.length,
        musicFolderId: musicFolderId,
      );
      albums.addAll(page);
      if (page.length < pageSize) return albums;
    }
  }

  Future<Album> getAlbum(String id) => _object(Album.fromJson, 'getAlbum', 'album', {'id': id});

  /// Songs of several albums, in order. Fetches a few albums at a time so a
  /// large discography doesn't flood the server.
  Future<List<Song>> getSongsOfAlbums(List<String> albumIds, {int concurrency = 4}) async {
    final songs = <Song>[];
    for (var i = 0; i < albumIds.length; i += concurrency) {
      final batch = await Future.wait(albumIds.skip(i).take(concurrency).map(getAlbum));
      for (final album in batch) {
        songs.addAll(album.songs);
      }
    }
    return songs;
  }

  Future<List<Artist>> getArtists({String? musicFolderId}) async {
    final r = await _get('getArtists', {'musicFolderId': musicFolderId});
    final indexes = jsonList((r['artists'] as Map?)?['index']);
    return [for (final i in indexes) ...jsonList(i['artist']).map(Artist.fromJson)];
  }

  Future<Artist> getArtist(String id) => _object(Artist.fromJson, 'getArtist', 'artist', {'id': id});

  Future<ArtistInfo> getArtistInfo(String id) =>
      _object(ArtistInfo.fromJson, 'getArtistInfo2', 'artistInfo2', {'id': id, 'count': 12});

  Future<List<Song>> getTopSongs(String artistName, {int count = 10}) =>
      _list(Song.fromJson, 'getTopSongs', 'topSongs', 'song', {'artist': artistName, 'count': count});

  Future<List<Song>> getRandomSongs({int size = 100, String? musicFolderId}) =>
      _list(Song.fromJson, 'getRandomSongs', 'randomSongs', 'song', {'size': size, 'musicFolderId': musicFolderId});

  Future<SearchResults> search(String query, {String? musicFolderId}) =>
      _search({'query': query, 'artistCount': 12, 'albumCount': 18, 'songCount': 30, 'musicFolderId': musicFolderId});

  /// One page of every song. Subsonic has no "list songs" call; Navidrome
  /// answers an empty `search3` query with the whole library.
  Future<List<Song>> getSongs({int size = 100, int offset = 0, String? musicFolderId}) async => (await _search({
    'query': '',
    'artistCount': 0,
    'albumCount': 0,
    'songCount': size,
    'songOffset': offset,
    'musicFolderId': musicFolderId,
  })).songs;

  /// Every song, in pages of [pageSize].
  Future<List<Song>> getAllSongs({String? musicFolderId, int pageSize = 500}) async {
    final songs = <Song>[];
    while (true) {
      final page = await getSongs(size: pageSize, offset: songs.length, musicFolderId: musicFolderId);
      songs.addAll(page);
      if (page.length < pageSize) return songs;
    }
  }

  Future<SearchResults> _search(Map<String, Object?> params) =>
      _object(SearchResults.fromJson, 'search3', 'searchResult3', params);

  // ---- Favorites --------------------------------------------------------

  Future<SearchResults> getStarred({String? musicFolderId}) =>
      _object(SearchResults.fromJson, 'getStarred2', 'starred2', {'musicFolderId': musicFolderId});

  Future<void> star({String? songId, String? albumId, String? artistId}) =>
      _get('star', {'id': songId, 'albumId': albumId, 'artistId': artistId});

  Future<void> unstar({String? songId, String? albumId, String? artistId}) =>
      _get('unstar', {'id': songId, 'albumId': albumId, 'artistId': artistId});

  // ---- Playlists --------------------------------------------------------

  Future<List<Playlist>> getPlaylists() => _list(Playlist.fromJson, 'getPlaylists', 'playlists', 'playlist');

  Future<Playlist> getPlaylist(String id) => _object(Playlist.fromJson, 'getPlaylist', 'playlist', {'id': id});

  Future<void> createPlaylist(String name, {List<String> songIds = const []}) =>
      _get('createPlaylist', {'name': name, 'songId': songIds});

  Future<void> addToPlaylist(String playlistId, List<String> songIds) =>
      _get('updatePlaylist', {'playlistId': playlistId, 'songIdToAdd': songIds});

  Future<void> removeFromPlaylist(String playlistId, int index) =>
      _get('updatePlaylist', {'playlistId': playlistId, 'songIndexToRemove': index});

  Future<void> deletePlaylist(String id) => _get('deletePlaylist', {'id': id});

  // ---- Playback reporting ----------------------------------------------

  Future<void> scrobble(String songId, {required bool submission}) => _get('scrobble', {
    'id': songId,
    'submission': submission,
    if (submission) 'time': DateTime.now().millisecondsSinceEpoch,
  });

  void close() => _http.close();
}
