import 'package:jewelcase/shared/models/artist.dart';
import 'package:jewelcase/shared/models/json.dart';

/// Biography and similar artists, from Last.fm through Navidrome.
class ArtistInfo {
  const ArtistInfo({this.biography, this.imageUrl, this.similar = const []});

  final String? biography;
  final String? imageUrl;
  final List<Artist> similar;

  factory ArtistInfo.fromJson(Json j) => ArtistInfo(
    biography: _cleanBio(jsonString(j['biography'])),
    imageUrl: jsonString(j['largeImageUrl'] ?? j['mediumImageUrl']),
    similar: jsonList(j['similarArtist']).map(Artist.fromJson).toList(),
  );

  // Last.fm bios end with an HTML "Read more" link; strip any markup.
  static String? _cleanBio(String? bio) {
    if (bio == null) return null;
    final text = bio.replaceAll(RegExp(r'<a [^>]*>.*?</a>\.?'), '').replaceAll(RegExp(r'<[^>]+>'), '').trim();
    return text.isEmpty ? null : text;
  }
}
