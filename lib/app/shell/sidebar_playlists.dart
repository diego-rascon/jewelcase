import 'package:jewelcase/app/shell/sidebar_item.dart';
import 'package:jewelcase/shared/models/playlist.dart';
import 'package:jewelcase/shared/navigation/app_route.dart';
import 'package:jewelcase/shared/navigation/destination.dart';
import 'package:jewelcase/shared/navigation/nav_controller.dart';
import 'package:jewelcase/shared/services/library_repository.dart';
import 'package:jewelcase/shared/state/playlists_controller.dart';
import 'package:jewelcase/shared/theme/radii.dart';
import 'package:jewelcase/shared/theme/spacing.dart';
import 'package:jewelcase/shared/theme/theme_context.dart';
import 'package:jewelcase/shared/widgets/feedback/async_view.dart';
import 'package:jewelcase/shared/widgets/media/playlist_cover.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Favorite songs followed by every playlist, each opening in the Playlists
/// section.
class SidebarPlaylists extends StatelessWidget {
  const SidebarPlaylists({super.key});

  @override
  Widget build(BuildContext context) {
    final nav = context.read<NavController>();
    final library = context.read<LibraryRepository>();
    // Refetch whenever a playlist is created, edited or deleted anywhere.
    final revision = context.select<PlaylistsController, int>((p) => p.revision);
    final open = context.select<NavController, String?>(
      (n) => n.current == Destination.playlists ? n.topRouteName : null,
    );
    Widget item(AppRoute route, Widget cover, String label) => SidebarItem(
      selected: open == route.name,
      onTap: () => nav.openIn(Destination.playlists, route),
      leading: cover,
      label: label,
    );
    final favorites = item(
      const FavoriteSongsRoute(),
      const FavoriteSongsCover(radius: Radii.xs),
      FavoriteSongsCover.title,
    );
    return AsyncView<List<Playlist>>(
      deps: [revision],
      load: library.playlists,
      // Too cramped for the full-page loading and error states; the
      // Playlists screen still reports errors.
      frame: (_) => Align(alignment: Alignment.topLeft, child: favorites),
      builder: (context, lists, _) => ListView(
        padding: const EdgeInsets.only(bottom: Space.sm),
        children: [
          favorites,
          if (lists.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(SidebarHeading.inset, Space.sm, SidebarHeading.inset, 0),
              child: Text('No playlists yet', style: context.mutedText.bodySmall),
            ),
          for (final p in lists) item(PlaylistRoute(p), PlaylistCover(playlist: p, radius: Radii.xs), p.name),
        ],
      ),
    );
  }
}
