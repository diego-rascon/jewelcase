/// A genre and how many albums carry it, counted by `genresOf`.
class Genre {
  const Genre({required this.name, required this.albumCount});

  final String name;
  final int albumCount;
}
