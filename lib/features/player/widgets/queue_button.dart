import 'package:jewelcase/features/player/now_playing/now_playing_route.dart';
import 'package:jewelcase/shared/navigation/nav_controller.dart';
import 'package:jewelcase/shared/platform/window_layout.dart';
import 'package:jewelcase/shared/theme/color_tokens.dart';
import 'package:jewelcase/shared/theme/theme_context.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Toggles the queue sidebar, or opens the queue in Now Playing when the
/// window is too narrow for the sidebar.
class QueueButton extends StatelessWidget {
  const QueueButton({super.key});

  @override
  Widget build(BuildContext context) {
    final nav = context.read<NavController>();
    final fits = context.layout.fitsQueueSidebar;
    final shown = fits && context.select<NavController, bool>((n) => n.queueOpen);
    return IconButton(
      tooltip: shown ? 'Hide queue' : 'Queue',
      isSelected: shown,
      onPressed: fits ? nav.toggleQueue : () => openNowPlaying(context, showQueue: true),
      icon: const Icon(LucideIcons.listMusic),
      style: IconButton.styleFrom(backgroundColor: shown ? context.colors.toggledFill : null),
    );
  }
}
