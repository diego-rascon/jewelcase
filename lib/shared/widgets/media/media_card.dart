import 'package:jewelcase/shared/menus/context_menu_region.dart';
import 'package:jewelcase/shared/menus/menu_action.dart';
import 'package:jewelcase/shared/menus/more_button.dart';
import 'package:jewelcase/shared/theme/icon_sizes.dart';
import 'package:jewelcase/shared/theme/motion.dart';
import 'package:jewelcase/shared/theme/radii.dart';
import 'package:jewelcase/shared/theme/shadows.dart';
import 'package:jewelcase/shared/theme/spacing.dart';
import 'package:jewelcase/shared/theme/theme_context.dart';
import 'package:jewelcase/shared/widgets/controls/hoverable.dart';
import 'package:jewelcase/shared/widgets/icons/filled_icon.dart';
import 'package:jewelcase/shared/widgets/icons/filled_icons.dart';
import 'package:jewelcase/shared/widgets/layout/frosted.dart';
import 'package:material_ui/material_ui.dart';

/// The chrome every card shares: artwork, then a title and subtitle. Cards
/// with [onPlay] show a play button (bottom left) and a "⋯" menu (bottom
/// right) on hover.
class MediaCard extends StatelessWidget {
  const MediaCard({
    super.key,
    required this.art,
    required this.title,
    required this.subtitle,
    required this.onTap,
    required this.actions,
    this.onPlay,
    this.round = false,
  });

  final Widget art;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final VoidCallback? onPlay;
  final List<MenuAction> Function() actions;

  /// Round art (artists) with the text centered under it.
  final bool round;

  @override
  Widget build(BuildContext context) {
    final align = round ? CrossAxisAlignment.center : CrossAxisAlignment.start;
    final textAlign = round ? TextAlign.center : TextAlign.start;
    return ContextMenuRegion(
      actions: actions,
      child: Hoverable(
        cursor: SystemMouseCursors.click,
        builder: (context, hovered, _) => GestureDetector(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: align,
            children: [
              Stack(
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(borderRadius: round ? Radii.full : Radii.md, boxShadow: Shadows.sm),
                    child: art,
                  ),
                  if (onPlay != null)
                    Positioned(
                      left: Space.sm,
                      right: Space.sm,
                      bottom: Space.sm,
                      child: _HoverButtons(visible: hovered, onPlay: onPlay!, actions: actions),
                    ),
                ],
              ),
              const SizedBox(height: Space.sm),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: textAlign,
                style: context.text.titleSmall,
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: textAlign,
                  style: context.mutedText.bodySmall,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Play and "⋯", fading in over the art while the card is hovered.
class _HoverButtons extends StatelessWidget {
  const _HoverButtons({required this.visible, required this.onPlay, required this.actions});

  final bool visible;
  final VoidCallback onPlay;
  final List<MenuAction> Function() actions;

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
    opacity: visible ? 1 : 0,
    duration: Motion.fast,
    child: IgnorePointer(
      ignoring: !visible,
      child: IconButtonTheme(
        data: compactIconButtons,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Frosted(
              edge: FrostedEdge.none,
              child: IconButton(tooltip: 'Play', icon: const FilledIcon(FilledIcons.play), onPressed: onPlay),
            ),
            Frosted(
              edge: FrostedEdge.none,
              child: MoreButton(actions: actions),
            ),
          ],
        ),
      ),
    ),
  );
}
