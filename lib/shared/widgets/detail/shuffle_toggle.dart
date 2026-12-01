import 'package:jewelcase/shared/actions/guarded.dart';
import 'package:jewelcase/shared/state/player_controller.dart';
import 'package:jewelcase/shared/theme/theme_context.dart';
import 'package:jewelcase/shared/widgets/controls/mode_icon.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Toggles the player's shuffle mode, which Play then uses.
class ShuffleToggle extends StatelessWidget {
  const ShuffleToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final player = context.read<PlayerController>();
    final on = context.select<PlayerController, bool>((p) => p.shuffle);
    final scheme = context.colors;
    return IconButton(
      tooltip: on ? 'Shuffle on' : 'Shuffle off',
      isSelected: on,
      color: on ? scheme.primary : scheme.onSurfaceVariant,
      onPressed: () => guarded(context, player.toggleShuffle),
      icon: ModeIcon(icon: LucideIcons.shuffle, on: on, color: scheme.primary),
    );
  }
}
