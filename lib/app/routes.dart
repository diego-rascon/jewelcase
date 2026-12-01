import 'package:jewelcase/features/albums/screens/album_detail_screen.dart';
import 'package:jewelcase/features/albums/screens/albums_screen.dart';
import 'package:jewelcase/features/artists/screens/artist_detail_screen.dart';
import 'package:jewelcase/features/artists/screens/artists_screen.dart';
import 'package:jewelcase/features/genres/screens/genre_screen.dart';
import 'package:jewelcase/features/genres/screens/genres_screen.dart';
import 'package:jewelcase/features/home/screens/home_screen.dart';
import 'package:jewelcase/features/library/screens/library_screen.dart';
import 'package:jewelcase/features/playlists/screens/favorite_songs_screen.dart';
import 'package:jewelcase/features/playlists/screens/playlist_detail_screen.dart';
import 'package:jewelcase/features/playlists/screens/playlists_screen.dart';
import 'package:jewelcase/features/search/screens/search_screen.dart';
import 'package:jewelcase/features/settings/screens/settings_screen.dart';
import 'package:jewelcase/features/songs/screens/songs_screen.dart';
import 'package:jewelcase/shared/navigation/app_route.dart';
import 'package:jewelcase/shared/navigation/destination.dart';
import 'package:material_ui/material_ui.dart';

// The route table: the only place that knows which screen each route and
// section shows.

/// The page [route] opens.
Widget pageFor(AppRoute route) => switch (route) {
  AlbumRoute(:final albumId) => AlbumDetailScreen(albumId: albumId),
  ArtistRoute(:final artistId) => ArtistDetailScreen(artistId: artistId),
  GenreRoute(:final genre) => GenreScreen(genre: genre),
  PlaylistRoute(:final playlist) => PlaylistDetailScreen(playlist: playlist),
  FavoriteSongsRoute() => const FavoriteSongsScreen(),
  SettingsRoute() => const SettingsScreen(),
  SectionRoute(:final destination) => rootFor(destination),
};

/// The screen at the root of section [d].
Widget rootFor(Destination d) => switch (d) {
  Destination.home => const HomeScreen(),
  Destination.search => const SearchScreen(),
  Destination.albums => const AlbumsScreen(),
  Destination.artists => const ArtistsScreen(),
  Destination.songs => const SongsScreen(),
  Destination.genres => const GenresScreen(),
  Destination.playlists => const PlaylistsScreen(),
  Destination.library => const LibraryScreen(),
};
