import 'package:jewelcase/shared/models/album.dart';
import 'package:jewelcase/shared/models/album_sort.dart';
import 'package:jewelcase/shared/utils/compare.dart';

/// Sorts [albums] the way the server would for [sort], for lists the server
/// can't sort itself (such as starred albums). Orders without a client-side
/// equivalent keep the given order, and so do ties.
List<Album> sortAlbums(List<Album> albums, AlbumSort sort) {
  final Comparator<Album>? compare = switch (sort) {
    AlbumSort.alphabeticalByName => (a, b) => compareText(a.name, b.name),
    AlbumSort.alphabeticalByArtist => (a, b) => compareBy([
      () => compareText(a.artist, b.artist),
      () => (a.year ?? 0).compareTo(b.year ?? 0),
    ]),
    AlbumSort.byYear => (a, b) => compareBy([
      () => (b.year ?? 0).compareTo(a.year ?? 0),
      () => compareText(a.name, b.name),
    ]),
    AlbumSort.newest => (a, b) => compareNewest(a.created, b.created),
    AlbumSort.recent => (a, b) => compareNewest(a.played, b.played),
    _ => null,
  };
  return compare == null ? albums : stableSorted(albums, compare);
}
