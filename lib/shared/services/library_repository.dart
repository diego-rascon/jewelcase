import 'package:async/async.dart';
import 'package:jewelcase/shared/api/subsonic_client.dart';
import 'package:jewelcase/shared/models/album.dart';
import 'package:jewelcase/shared/models/album_sort.dart';
import 'package:jewelcase/shared/models/artist.dart';
import 'package:jewelcase/shared/models/artist_info.dart';
import 'package:jewelcase/shared/models/playlist.dart';
import 'package:jewelcase/shared/models/search_results.dart';
import 'package:jewelcase/shared/models/song.dart';
import 'package:jewelcase/shared/state/playlists_controller.dart';
import 'package:jewelcase/shared/state/session_controller.dart';
import 'package:jewelcase/shared/utils/compare.dart';

/// Everything the screens read from the server. Widgets go through here, not
/// the client: it limits each request to the selected library, and caches
/// the lists several screens share (every album, the artists, the
/// playlists). The caches reset when the account or library changes, when a
/// playlist changes, and on [refresh] (pull-to-refresh).
class LibraryRepository {
  LibraryRepository(this._session, this._playlists) {
    _session.addListener(_onSession);
    _playlists.addListener(_onPlaylists);
  }

  /// How long a cached list stays fresh.
  static const _maxAge = Duration(minutes: 10);

  /// How many songs "Shuffle library" plays.
  static const _randomSongs = 200;

  final SessionController _session;
  final PlaylistsController _playlists;
  Object? _key;

  // Replaced rather than invalidated, so a fetch still running for an old
  // library can't fill the new cache.
  var _allAlbums = AsyncCache<List<Album>>(_maxAge);
  var _artists = AsyncCache<List<Artist>>(_maxAge);
  var _playlistList = AsyncCache<List<Playlist>>(_maxAge);

  SubsonicClient get _client => _session.client;
  String? get _library => _session.libraryId;

  // Cached.

  /// Every album, for the screens that count or order the whole library.
  Future<List<Album>> allAlbums() => _allAlbums.fetch(() => _client.getAllAlbums(musicFolderId: _library));

  /// Every artist, by name.
  Future<List<Artist>> artists() => _artists.fetch(
    () async => stableSorted(await _client.getArtists(musicFolderId: _library), (a, b) => compareText(a.name, b.name)),
  );

  /// Every playlist (playlists aren't limited to a library).
  Future<List<Playlist>> playlists() => _playlistList.fetch(_client.getPlaylists);

  /// Drops every cached list.
  void refresh() {
    _allAlbums = AsyncCache(_maxAge);
    _artists = AsyncCache(_maxAge);
    _playlistList = AsyncCache(_maxAge);
  }

  // Pages, from [offset].

  Future<List<Album>> albums(AlbumSort sort, {required int size, int offset = 0}) =>
      _client.getAlbumList(sort, size: size, offset: offset, musicFolderId: _library);

  Future<List<Album>> albumsByGenre(String genre, {required int size, int offset = 0}) =>
      _client.getAlbumsByGenre(genre, size: size, offset: offset, musicFolderId: _library);

  Future<List<Song>> songs({required int size, int offset = 0}) =>
      _client.getSongs(size: size, offset: offset, musicFolderId: _library);

  Future<List<Song>> allSongs() => _client.getAllSongs(musicFolderId: _library);

  // Single items and searches.

  Future<Album> album(String id) => _client.getAlbum(id);
  Future<Artist> artist(String id) => _client.getArtist(id);
  Future<ArtistInfo> artistInfo(String id) => _client.getArtistInfo(id);
  Future<List<Song>> topSongs(String artistName) => _client.getTopSongs(artistName);
  Future<Playlist> playlist(String id) => _client.getPlaylist(id);
  Future<SearchResults> starred() => _client.getStarred(musicFolderId: _library);
  Future<SearchResults> search(String query) => _client.search(query, musicFolderId: _library);

  // The songs behind each thing played as a whole.

  /// The album's songs; fetched unless [album] already has them.
  Future<List<Song>> albumSongs(Album album) async =>
      album.songs.isNotEmpty ? album.songs : (await this.album(album.id)).songs;

  Future<List<Song>> playlistSongs(String playlistId) async => (await playlist(playlistId)).songs;

  /// The starred songs in the selected library.
  Future<List<Song>> favoriteSongs() async => (await starred()).songs;

  /// A random selection from the selected library.
  Future<List<Song>> randomSongs() => _client.getRandomSongs(size: _randomSongs, musicFolderId: _library);

  /// Every song of [albums], album by album.
  Future<List<Song>> songsOfAlbums(List<Album> albums) => _client.getSongsOfAlbums([for (final a in albums) a.id]);

  void _onSession() {
    final key = (_session.credentials?.accountKey, _library);
    if (key == _key) return;
    _key = key;
    refresh();
  }

  void _onPlaylists() => _playlistList = AsyncCache(_maxAge);

  void dispose() {
    _session.removeListener(_onSession);
    _playlists.removeListener(_onPlaylists);
  }
}
