import 'package:jewelcase/shared/models/json.dart';
import 'package:jewelcase/shared/models/song.dart';

class Playlist {
  const Playlist({
    required this.id,
    required this.name,
    this.comment,
    this.owner,
    this.songCount = 0,
    this.duration = Duration.zero,
    this.coverArt,
    this.changed,
    this.songs = const [],
  });

  final String id;
  final String name;
  final String? comment;
  final String? owner;
  final int songCount;
  final Duration duration;
  final String? coverArt;

  /// Last edit. The server doesn't record when a playlist was played.
  final DateTime? changed;

  /// Only populated by `getPlaylist`.
  final List<Song> songs;

  factory Playlist.fromJson(Json j) => Playlist(
    id: '${j['id']}',
    name: jsonString(j['name']) ?? 'Untitled playlist',
    comment: jsonString(j['comment']),
    owner: jsonString(j['owner']),
    songCount: jsonInt(j['songCount']),
    duration: jsonSeconds(j['duration']),
    coverArt: jsonString(j['coverArt']),
    changed: jsonDate(j['changed']),
    songs: jsonList(j['entry']).map(Song.fromJson).toList(),
  );
}
