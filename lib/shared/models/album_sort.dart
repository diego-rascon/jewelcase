/// Sort orders accepted by `getAlbumList2`.
enum AlbumSort {
  newest('newest', 'Recently added'),
  recent('recent', 'Recently played'),
  frequent('frequent', 'Most played'),
  alphabeticalByName('alphabeticalByName', 'Title'),
  alphabeticalByArtist('alphabeticalByArtist', 'Artist'),
  random('random', 'Random'),
  starred('starred', 'Favorites'),

  /// Newest year first (see `SubsonicClient.getAlbumList`).
  byYear('byYear', 'Year');

  const AlbumSort(this.apiValue, this.label);

  final String apiValue;
  final String label;
}
