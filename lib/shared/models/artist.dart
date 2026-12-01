import 'package:jewelcase/shared/models/album.dart';
import 'package:jewelcase/shared/models/json.dart';

class Artist {
  const Artist({
    required this.id,
    required this.name,
    this.coverArt,
    this.imageUrl,
    this.albumCount = 0,
    this.starred = false,
    this.albums = const [],
  });

  final String id;
  final String name;
  final String? coverArt;
  final String? imageUrl;
  final int albumCount;
  final bool starred;

  /// Only populated by `getArtist`.
  final List<Album> albums;

  factory Artist.fromJson(Json j) => Artist(
    id: '${j['id']}',
    name: jsonString(j['name']) ?? 'Unknown artist',
    coverArt: jsonString(j['coverArt']),
    imageUrl: jsonString(j['artistImageUrl']),
    albumCount: jsonInt(j['albumCount']),
    starred: j['starred'] != null,
    albums: jsonList(j['album']).map(Album.fromJson).toList(),
  );
}
