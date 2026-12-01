import 'package:jewelcase/features/playlists/widgets/song_list_page.dart';
import 'package:jewelcase/shared/actions/guarded.dart';
import 'package:jewelcase/shared/dialogs/confirm.dart';
import 'package:jewelcase/shared/menus/menu_action.dart';
import 'package:jewelcase/shared/models/playlist.dart';
import 'package:jewelcase/shared/services/library_repository.dart';
import 'package:jewelcase/shared/state/playlists_controller.dart';
import 'package:jewelcase/shared/theme/theme_context.dart';
import 'package:jewelcase/shared/widgets/controls/download_button.dart';
import 'package:jewelcase/shared/widgets/feedback/async_view.dart';
import 'package:jewelcase/shared/widgets/feedback/empty_state.dart';
import 'package:jewelcase/shared/widgets/media/playlist_cover.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class PlaylistDetailScreen extends StatefulWidget {
  const PlaylistDetailScreen({super.key, required this.playlist});

  final Playlist playlist;

  @override
  State<PlaylistDetailScreen> createState() => _PlaylistDetailScreenState();
}

class _PlaylistDetailScreenState extends State<PlaylistDetailScreen> {
  /// Set while a removal is applied and the list reloaded: the server removes
  /// by position, so positions from a stale list would hit the wrong song.
  bool _editing = false;

  Future<void> _remove(int position, Future<void> Function() reload) async {
    final playlists = context.read<PlaylistsController>();
    setState(() => _editing = true);
    try {
      await guarded(context, () => playlists.removeSong(widget.playlist.id, position));
      if (mounted) await reload();
    } finally {
      if (mounted) setState(() => _editing = false);
    }
  }

  Future<void> _delete(Playlist p) async {
    final ok = await confirm(
      context,
      title: 'Delete “${p.name}”?',
      message: 'This removes the playlist from your server. Songs are not affected.',
      action: 'Delete',
    );
    if (!ok || !mounted) return;
    final playlists = context.read<PlaylistsController>();
    final nav = Navigator.of(context);
    await guarded(context, () async {
      await playlists.delete(p.id);
      nav.pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    final library = context.read<LibraryRepository>();
    return AsyncView<Playlist>(
      frame: AsyncView.page,
      load: () => library.playlist(widget.playlist.id),
      builder: (context, p, reload) => SongListPage(
        songs: p.songs,
        cover: PlaylistCover(playlist: p),
        tintCoverId: p.coverArt,
        title: p.name,
        subtitle: p.comment == null || p.comment!.isEmpty ? null : Text(p.comment!, style: context.mutedText.bodyLarge),
        details: [p.owner],
        actions: const [DownloadButton()],
        menuActions: [MenuAction('Delete playlist', LucideIcons.trash2, () => _delete(p))],
        rowActions: (position) => [
          if (!_editing) MenuAction('Remove from playlist', LucideIcons.circleMinus, () => _remove(position, reload)),
        ],
        empty: const EmptyState(
          icon: LucideIcons.music,
          title: 'This playlist is empty',
          message: 'Use “Add to playlist…” on any song or album.',
        ),
      ),
    );
  }
}
