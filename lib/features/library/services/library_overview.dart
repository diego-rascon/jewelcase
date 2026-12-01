import 'package:jewelcase/shared/models/album.dart';
import 'package:jewelcase/shared/models/album_sort.dart';
import 'package:jewelcase/shared/models/artist.dart';
import 'package:jewelcase/shared/models/genre.dart';
import 'package:jewelcase/shared/models/song.dart';
import 'package:jewelcase/shared/services/library_repository.dart';
import 'package:jewelcase/shared/utils/album_sorting.dart';
import 'package:jewelcase/shared/utils/library_order.dart';

/// What the phone Library overview shows: the start of each section, most
/// recently played first.
typedef LibraryOverview = ({List<Album> albums, List<Artist> artists, List<Song> songs, List<Genre> genres});

const overviewCards = 12;
const overviewSongRows = 4;
const overviewSongs = overviewSongRows * 3;

/// How many of the last played albums to look for the last played songs in.
/// The n-th last played song is on one of the n last played albums, so this
/// many gets at least that many songs right.
const _songAlbums = 8;

Future<LibraryOverview> loadLibraryOverview(LibraryRepository library) async {
  // Every album, for the artists' and genres' last plays and the genre counts.
  final (all, artists) = await (library.allAlbums(), library.artists()).wait;
  final albums = sortAlbums(all, AlbumSort.recent);
  final played = [
    for (final a in albums.take(_songAlbums))
      if (a.played != null) a,
  ];
  // Nothing played yet: the start of the Songs screen instead.
  final songs = played.isEmpty
      ? await library.songs(size: overviewSongs)
      : newestFirst(await library.songsOfAlbums(played), (s) => s.played);
  return (
    albums: albums.take(overviewCards).toList(),
    artists: artistsByRecentPlay(artists, all).take(overviewCards).toList(),
    songs: songs.take(overviewSongs).toList(),
    genres: genresByRecentPlay(all).take(overviewCards).toList(),
  );
}
