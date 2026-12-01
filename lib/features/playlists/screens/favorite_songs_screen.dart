import 'package:jewelcase/features/playlists/widgets/song_list_page.dart';
import 'package:jewelcase/shared/actions/guarded.dart';
import 'package:jewelcase/shared/menus/menu_action.dart';
import 'package:jewelcase/shared/models/song.dart';
import 'package:jewelcase/shared/services/library_repository.dart';
import 'package:jewelcase/shared/state/favorites_controller.dart';
import 'package:jewelcase/shared/state/session_controller.dart';
import 'package:jewelcase/shared/widgets/feedback/async_view.dart';
import 'package:jewelcase/shared/widgets/feedback/empty_state.dart';
import 'package:jewelcase/shared/widgets/media/playlist_cover.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Automatic playlist of every starred song in the selected library.
class FavoriteSongsScreen extends StatelessWidget {
  const FavoriteSongsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final libraryId = context.select<SessionController, String?>((s) => s.libraryId);
    final library = context.read<LibraryRepository>();
    final favorites = context.read<FavoritesController>();
    return AsyncView<List<Song>>(
      frame: AsyncView.page,
      deps: [libraryId],
      load: () async {
        // The starred state covers all libraries; the list only the selected
        // one, which needs its own request.
        final all = favorites.refresh();
        if (libraryId == null) return (await all).songs;
        final (_, songs) = await (all, library.favoriteSongs()).wait;
        return songs;
      },
      builder: (context, songs, reload) {
        // Hide songs unstarred since the list was loaded.
        final favs = context.watch<FavoritesController>();
        return SongListPage(
          songs: songs.where((s) => favs.isFavorite(s.id)).toList(),
          cover: const FavoriteSongsCover(),
          title: FavoriteSongsCover.title,
          menuActions: [MenuAction('Refresh', LucideIcons.refreshCw, () => guarded(context, reload))],
          empty: const EmptyState(
            icon: LucideIcons.star,
            title: 'No favorite songs yet',
            message: 'Tap the star on any song to save it here.',
          ),
        );
      },
    );
  }
}
