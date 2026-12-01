import 'package:collection/collection.dart';
import 'package:jewelcase/shared/models/album.dart';
import 'package:jewelcase/shared/models/artist.dart';
import 'package:jewelcase/shared/models/genre.dart';
import 'package:jewelcase/shared/utils/compare.dart';

/// The genres of [albums] with how many albums carry each, by name. Counted
/// here rather than taken from `getGenres`, whose counts the server saves at
/// scan time: they include missing albums and every library, so they don't
/// match what `getAlbumList2?type=byGenre` returns.
List<Genre> genresOf(Iterable<Album> albums) {
  final albumsByGenre = [
    for (final album in albums)
      for (final genre in album.genres) (genre: genre, album: album.id),
  ].groupSetsBy((tag) => tag.genre);
  return [for (final MapEntry(:key, :value) in albumsByGenre.entries) Genre(name: key, albumCount: value.length)]
    ..sort((a, b) => compareText(a.name, b.name));
}

/// [items] with the newest [date] first and undated items last. Ties keep
/// their order.
List<T> newestFirst<T>(Iterable<T> items, DateTime? Function(T) date) =>
    stableSorted(items, (a, b) => compareNewest(date(a), date(b)));

/// The latest play of each key's albums, for ordering things that have no
/// play date of their own (artists, genres) by their albums'.
Map<String, DateTime> _lastPlayed(Iterable<Album> albums, Iterable<String> Function(Album) keys) {
  final last = <String, DateTime>{};
  for (final album in albums) {
    final played = album.played;
    if (played == null) continue;
    for (final key in keys(album)) {
      final prev = last[key];
      if (prev == null || played.isAfter(prev)) last[key] = played;
    }
  }
  return last;
}

/// [artists], the one whose album was played last first; artists never
/// played keep their order at the end.
List<Artist> artistsByRecentPlay(List<Artist> artists, Iterable<Album> albums) {
  final last = _lastPlayed(albums, (a) => [?a.artistId]);
  return newestFirst(artists, (a) => last[a.id]);
}

/// The genres of [albums] (see [genresOf]), the one whose album was played
/// last first; genres never played follow by name.
List<Genre> genresByRecentPlay(Iterable<Album> albums) {
  final last = _lastPlayed(albums, (a) => a.genres);
  return newestFirst(genresOf(albums), (g) => last[g.name]);
}
