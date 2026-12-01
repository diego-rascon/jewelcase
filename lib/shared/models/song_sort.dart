enum SongSortField { title, artist, album, duration }

/// A column sort for song lists; `null` stands for the list's own order.
typedef SongSort = ({SongSortField field, bool descending});
