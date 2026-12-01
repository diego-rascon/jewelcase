import 'package:jewelcase/shared/models/json.dart';

class Song {
  const Song({
    required this.id,
    required this.title,
    this.album,
    this.albumId,
    this.artist,
    this.artistId,
    this.track,
    this.discNumber,
    this.year,
    this.duration = Duration.zero,
    this.coverArt,
    this.starred = false,
    this.suffix,
    this.bitRate,
    this.played,
  });

  final String id;
  final String title;
  final String? album;
  final String? albumId;
  final String? artist;
  final String? artistId;
  final int? track;
  final int? discNumber;
  final int? year;
  final Duration duration;
  final String? coverArt;
  final bool starred;
  final String? suffix;
  final int? bitRate;

  /// Last play (OpenSubsonic); null if never played or not reported.
  final DateTime? played;

  factory Song.fromJson(Json j) => Song(
    id: '${j['id']}',
    title: jsonString(j['title']) ?? 'Unknown title',
    album: jsonString(j['album']),
    albumId: jsonString(j['albumId']),
    artist: jsonString(j['artist']),
    artistId: jsonString(j['artistId']),
    track: jsonIntOrNull(j['track']),
    discNumber: jsonIntOrNull(j['discNumber']),
    year: jsonIntOrNull(j['year']),
    duration: jsonSeconds(j['duration']),
    coverArt: jsonString(j['coverArt']),
    starred: j['starred'] != null,
    suffix: jsonString(j['suffix']),
    bitRate: jsonIntOrNull(j['bitRate']),
    played: jsonDate(j['played']),
  );
}

/// The total length of [songs].
Duration totalDuration(Iterable<Song> songs) => songs.fold(Duration.zero, (sum, s) => sum + s.duration);
