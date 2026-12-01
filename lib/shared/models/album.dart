import 'package:jewelcase/shared/models/json.dart';
import 'package:jewelcase/shared/models/song.dart';

class Album {
  const Album({
    required this.id,
    required this.name,
    this.artist,
    this.artistId,
    this.coverArt,
    this.songCount = 0,
    this.duration = Duration.zero,
    this.year,
    this.genres = const [],
    this.starred = false,
    this.created,
    this.played,
    this.songs = const [],
  });

  final String id;
  final String name;
  final String? artist;
  final String? artistId;
  final String? coverArt;
  final int songCount;
  final Duration duration;
  final int? year;

  /// Every genre of the album (OpenSubsonic `genres`), or the single
  /// Subsonic `genre` on servers without it.
  final List<String> genres;
  final bool starred;

  /// When the album was added to the library.
  final DateTime? created;

  /// Last play (OpenSubsonic); null if never played or not reported.
  final DateTime? played;

  /// Only populated by `getAlbum`.
  final List<Song> songs;

  factory Album.fromJson(Json j) => Album(
    id: '${j['id']}',
    name: jsonString(j['name'] ?? j['title']) ?? 'Unknown album',
    artist: jsonString(j['artist']),
    artistId: jsonString(j['artistId']),
    coverArt: jsonString(j['coverArt']),
    songCount: jsonInt(j['songCount']),
    duration: jsonSeconds(j['duration']),
    year: jsonIntOrNull(j['year']),
    genres: _genres(j),
    starred: j['starred'] != null,
    created: jsonDate(j['created']),
    played: jsonDate(j['played']),
    songs: jsonList(j['song']).map(Song.fromJson).toList(),
  );

  static List<String> _genres(Json j) {
    final names = {for (final g in jsonList(j['genres'])) ?jsonString(g['name'])}.where((n) => n.isNotEmpty).toList();
    if (names.isNotEmpty) return names;
    final single = jsonString(j['genre']);
    return single == null || single.isEmpty ? const [] : [single];
  }
}
