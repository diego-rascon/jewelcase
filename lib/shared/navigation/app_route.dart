import 'package:jewelcase/shared/models/playlist.dart';
import 'package:jewelcase/shared/navigation/destination.dart';

/// A page that can be opened from anywhere. Features own their pages and
/// `app/routes.dart` builds each route's page, so code that opens a page
/// never imports another feature's screens. Open one with `context.open`.
sealed class AppRoute {
  const AppRoute();

  /// Identifies the page on top of a section (see `NavController.topRouteName`),
  /// so the sidebar can highlight it.
  String? get name => null;
}

final class AlbumRoute extends AppRoute {
  const AlbumRoute(this.albumId);

  final String albumId;
}

final class ArtistRoute extends AppRoute {
  const ArtistRoute(this.artistId);

  final String artistId;
}

final class GenreRoute extends AppRoute {
  const GenreRoute(this.genre);

  final String genre;
}

final class PlaylistRoute extends AppRoute {
  const PlaylistRoute(this.playlist);

  final Playlist playlist;

  @override
  String get name => 'playlist/${playlist.id}';
}

/// The automatic Favorite songs playlist.
final class FavoriteSongsRoute extends AppRoute {
  const FavoriteSongsRoute();

  @override
  String get name => 'playlist:favorites';
}

final class SettingsRoute extends AppRoute {
  const SettingsRoute();
}

/// Phones: a section's full screen, pushed from the Library overview.
final class SectionRoute extends AppRoute {
  const SectionRoute(this.destination);

  final Destination destination;
}
