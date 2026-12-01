import 'package:jewelcase/shared/models/album.dart';
import 'package:jewelcase/shared/models/artist.dart';
import 'package:jewelcase/shared/models/json.dart';
import 'package:jewelcase/shared/models/song.dart';

/// Artists, albums and songs together: search results and starred items.
class SearchResults {
  const SearchResults({this.artists = const [], this.albums = const [], this.songs = const []});

  final List<Artist> artists;
  final List<Album> albums;
  final List<Song> songs;

  bool get isEmpty => artists.isEmpty && albums.isEmpty && songs.isEmpty;

  factory SearchResults.fromJson(Json j) => SearchResults(
    artists: jsonList(j['artist']).map(Artist.fromJson).toList(),
    albums: jsonList(j['album']).map(Album.fromJson).toList(),
    songs: jsonList(j['song']).map(Song.fromJson).toList(),
  );
}
