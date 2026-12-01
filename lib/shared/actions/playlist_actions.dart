import 'package:jewelcase/shared/actions/guarded.dart';
import 'package:jewelcase/shared/dialogs/prompt_text.dart';
import 'package:jewelcase/shared/models/playlist.dart';
import 'package:jewelcase/shared/services/library_repository.dart';
import 'package:jewelcase/shared/state/playlists_controller.dart';
import 'package:jewelcase/shared/theme/spacing.dart';
import 'package:jewelcase/shared/theme/theme_context.dart';
import 'package:jewelcase/shared/utils/format.dart';
import 'package:jewelcase/shared/widgets/layout/list_sheet.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Asks for a new playlist's name; `null` when cancelled or left empty.
Future<String?> _promptPlaylistName(BuildContext context) async {
  final name = await promptText(context, title: 'New playlist', hint: 'Playlist name', action: 'Create');
  return name == null || name.isEmpty ? null : name;
}

/// Asks for a name and creates an empty playlist.
Future<void> createPlaylist(BuildContext context) async {
  final playlists = context.read<PlaylistsController>();
  final name = await _promptPlaylistName(context);
  if (name == null || !context.mounted) return;
  await guarded(context, () => playlists.create(name));
}

/// Lets the user pick a playlist (or create one) to add [songIds] to.
Future<void> showAddToPlaylist(BuildContext context, List<String> songIds) async {
  final library = context.read<LibraryRepository>();
  final playlists = context.read<PlaylistsController>();
  // Requested once: the sheet's builder reruns on resizes and keyboard changes.
  final request = library.playlists();
  // A playlist, or `true` for a new one.
  final choice = await showListSheet<Object>(context, builder: (context) => [_PlaylistChoices(request: request)]);
  if (choice == null || !context.mounted) return;
  if (choice is Playlist) {
    await guarded(context, () => playlists.addSongs(choice.id, songIds), success: 'Added to ${choice.name}');
    return;
  }
  final name = await _promptPlaylistName(context);
  if (name == null || !context.mounted) return;
  await guarded(context, () => playlists.create(name, songIds: songIds), success: 'Created $name');
}

class _PlaylistChoices extends StatelessWidget {
  const _PlaylistChoices({required this.request});

  final Future<List<Playlist>> request;

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: request,
    builder: (context, snap) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.md, 0, Space.md, Space.md),
          child: Text('Add to playlist', style: context.text.titleLarge),
        ),
        ListTile(
          leading: const CircleAvatar(child: Icon(LucideIcons.plus)),
          title: const Text('New playlist'),
          onTap: () => Navigator.pop(context, true),
        ),
        if (snap.connectionState != ConnectionState.done)
          const Padding(
            padding: EdgeInsets.all(Space.xxl),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (snap.hasError)
          ListTile(
            leading: Icon(LucideIcons.cloudOff, color: context.colors.error),
            title: const Text('Couldn’t load your playlists'),
            subtitle: Text('${snap.error}'),
          ),
        for (final p in snap.data ?? const <Playlist>[])
          ListTile(
            leading: const CircleAvatar(child: Icon(LucideIcons.listMusic)),
            title: Text(p.name),
            subtitle: Text(plural(p.songCount, 'song')),
            onTap: () => Navigator.pop(context, p),
          ),
      ],
    ),
  );
}
