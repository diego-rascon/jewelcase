import 'package:jewelcase/shared/actions/playlist_actions.dart';
import 'package:jewelcase/shared/models/playlist.dart';
import 'package:jewelcase/shared/services/library_repository.dart';
import 'package:jewelcase/shared/state/playlists_controller.dart';
import 'package:jewelcase/shared/widgets/feedback/async_page.dart';
import 'package:jewelcase/shared/widgets/layout/card_grid.dart';
import 'package:jewelcase/shared/widgets/media/playlist_card.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Favorite songs, then every playlist, as cards.
class PlaylistsScreen extends StatelessWidget {
  const PlaylistsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final library = context.read<LibraryRepository>();
    // Refetch whenever a playlist is created, edited or deleted anywhere.
    final revision = context.select<PlaylistsController, int>((p) => p.revision);
    return AsyncPage<List<Playlist>>(
      title: 'Playlists',
      actions: [
        FilledButton.tonalIcon(
          onPressed: () => createPlaylist(context),
          icon: const Icon(LucideIcons.plus),
          label: const Text('New playlist'),
        ),
      ],
      deps: [revision],
      load: library.playlists,
      onRefresh: library.refresh,
      // Favorite songs always comes first, so the grid is never empty.
      slivers: (context, lists) => [
        CardGridSliver(
          itemCount: lists.length + 1,
          itemBuilder: (context, i) => i == 0 ? const FavoriteSongsCard() : PlaylistCard(playlist: lists[i - 1]),
        ),
      ],
    );
  }
}
