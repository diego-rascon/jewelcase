import 'package:jewelcase/shared/actions/entity_actions.dart';
import 'package:jewelcase/shared/menus/more_button.dart';
import 'package:jewelcase/shared/models/song.dart';
import 'package:jewelcase/shared/theme/color_tokens.dart';
import 'package:jewelcase/shared/theme/icon_sizes.dart';
import 'package:jewelcase/shared/theme/theme_context.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Lyrics · queue · more, spread under the controls so the outer buttons line
/// up with shuffle and repeat.
class ActionRow extends StatelessWidget {
  const ActionRow({super.key, required this.song, required this.queueShown, required this.onToggleQueue});

  final Song song;
  final bool queueShown;
  final VoidCallback onToggleQueue;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      // A placeholder for the layout: lyrics aren't built yet.
      IconButton(
        tooltip: 'Lyrics',
        iconSize: IconSizes.large,
        onPressed: () {},
        icon: const Icon(LucideIcons.micVocal),
      ),
      IconButton(
        tooltip: queueShown ? 'Hide queue' : 'Show queue',
        isSelected: queueShown,
        iconSize: IconSizes.large,
        onPressed: onToggleQueue,
        icon: const Icon(LucideIcons.listMusic),
        selectedIcon: Icon(LucideIcons.listMusic, color: context.colors.onSurface),
        style: IconButton.styleFrom(backgroundColor: queueShown ? context.colors.toggledFill : null),
      ),
      MoreButton(size: IconSizes.large, actions: () => songActions(context, song)),
    ],
  );
}
