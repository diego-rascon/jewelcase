import 'package:jewelcase/shared/theme/color_tokens.dart';
import 'package:jewelcase/shared/theme/icon_sizes.dart';
import 'package:jewelcase/shared/theme/radii.dart';
import 'package:jewelcase/shared/theme/sizes.dart';
import 'package:jewelcase/shared/theme/spacing.dart';
import 'package:jewelcase/shared/theme/theme_context.dart';
import 'package:material_ui/material_ui.dart';

/// The sidebar items' inset from its edges, and their content's.
const _itemMargin = Space.sm;
const _itemPadding = Space.md;

/// Between consecutive items.
const _itemGap = Space.xxs / 2;

/// A row of the sidebar: a section or a playlist.
class SidebarItem extends StatelessWidget {
  const SidebarItem({
    super.key,
    required this.selected,
    required this.onTap,
    required this.leading,
    required this.label,
  });

  final bool selected;
  final VoidCallback onTap;

  /// An icon, or a cover filling the icon's slot.
  final Widget leading;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: _itemMargin, vertical: _itemGap),
      child: Material(
        color: selected ? scheme.selectedFill : Colors.transparent,
        borderRadius: Radii.sm,
        child: InkWell(
          borderRadius: Radii.sm,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: _itemPadding, vertical: Space.sm),
            child: Row(
              spacing: Space.md,
              children: [
                // Icons pick up the item's color and size; covers fill the box.
                IconTheme.merge(
                  data: IconThemeData(
                    size: IconSizes.small,
                    color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
                  ),
                  child: SizedBox.square(
                    dimension: IconSizes.medium,
                    child: Center(child: leading),
                  ),
                ),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyMedium?.copyWith(
                      color: selected ? scheme.onSurface : scheme.secondaryContent,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A heading between the sidebar's groups, lined up with the items' labels.
class SidebarHeading extends StatelessWidget {
  const SidebarHeading(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  static const inset = _itemMargin + _itemPadding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(inset, Space.lg, trailing == null ? inset : Space.md, Space.xs),
    child: SizedBox(
      height: Sizes.headingRow,
      child: Row(
        children: [
          Expanded(
            child: Text(text, style: context.mutedText.labelMedium?.copyWith(fontWeight: FontWeight.w600)),
          ),
          ?trailing,
        ],
      ),
    ),
  );
}
