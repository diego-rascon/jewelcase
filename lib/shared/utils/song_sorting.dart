import 'package:jewelcase/shared/models/song.dart';
import 'package:jewelcase/shared/models/song_sort.dart';
import 'package:jewelcase/shared/utils/compare.dart';

/// Sorts [songs] by [sort], pairing each song with its original position
/// (playlists edit by position). Ties keep the original order.
List<(int, Song)> sortSongs(List<Song> songs, SongSort? sort) {
  final indexed = songs.indexed.toList();
  if (sort == null) return indexed;
  // Keys are computed once up front: the Songs screen sorts whole libraries.
  List<String> keys(String? Function(Song) of) => [for (final s in songs) (of(s) ?? '').toLowerCase()];
  final titles = keys((s) => s.title);
  final artists = keys((s) => s.artist);
  final albums = keys((s) => s.album);
  int albumOrder(int a, int b) => compareBy([
    () => albums[a].compareTo(albums[b]),
    () => (songs[a].discNumber ?? 0).compareTo(songs[b].discNumber ?? 0),
    () => (songs[a].track ?? 0).compareTo(songs[b].track ?? 0),
  ]);

  final int Function(int, int) compare = switch (sort.field) {
    SongSortField.title => (a, b) => compareBy([
      () => titles[a].compareTo(titles[b]),
      () => artists[a].compareTo(artists[b]),
    ]),
    SongSortField.artist => (a, b) => compareBy([() => artists[a].compareTo(artists[b]), () => albumOrder(a, b)]),
    SongSortField.album => albumOrder,
    SongSortField.duration => (a, b) => songs[a].duration.compareTo(songs[b].duration),
  };
  final sign = sort.descending ? -1 : 1;
  return indexed..stableSort((a, b) => compare(a.$1, b.$1) * sign);
}
