import 'package:jewelcase/shared/actions/guarded.dart';
import 'package:jewelcase/shared/actions/play_actions.dart';
import 'package:jewelcase/shared/actions/playlist_actions.dart';
import 'package:jewelcase/shared/menus/menu_action.dart';
import 'package:jewelcase/shared/state/player_controller.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// The menu actions for a group of songs that [load] fetches: Play next, Add
/// to queue and Add to playlist…, after Play and Shuffle with [includePlay]
/// (for places that don't already have those as buttons). Every song, album
/// and playlist menu starts with these.
List<MenuAction> queueActions(BuildContext context, SongsLoader load, {bool includePlay = false}) {
  final player = context.read<PlayerController>();
  return [
    if (includePlay) ...[
      MenuAction('Play', LucideIcons.play, () => playFrom(context, load)),
      MenuAction('Shuffle', LucideIcons.shuffle, () => playFrom(context, load, shuffle: true)),
    ],
    MenuAction(
      'Play next',
      LucideIcons.listStart,
      () => guarded(context, () async => player.playNext(await load()), success: 'Playing next'),
    ),
    MenuAction(
      'Add to queue',
      LucideIcons.listEnd,
      () => guarded(context, () async => player.addToQueue(await load()), success: 'Added to queue'),
    ),
    MenuAction(
      'Add to playlist…',
      LucideIcons.listPlus,
      () => guarded(context, () async {
        final ids = [for (final s in await load()) s.id];
        if (context.mounted) await showAddToPlaylist(context, ids);
      }),
    ),
  ];
}
