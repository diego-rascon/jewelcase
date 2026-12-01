import 'package:jewelcase/shared/models/song_sort.dart';
import 'package:jewelcase/shared/theme/icon_sizes.dart';
import 'package:jewelcase/shared/theme/radii.dart';
import 'package:jewelcase/shared/theme/spacing.dart';
import 'package:jewelcase/shared/theme/theme_context.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// A column heading of a `SongListHeader`, which cycles that column's sort.
class SortButton extends StatelessWidget {
  const SortButton({
    super.key,
    required this.label,
    required this.field,
    required this.sort,
    required this.onSort,
    this.icon,
    this.end = false,
  });

  final String label;
  final SongSortField field;
  final SongSort? sort;
  final ValueChanged<SongSort?> onSort;

  /// Shown instead of [label], which then only appears as the tooltip.
  final IconData? icon;

  /// Right-aligned column: the arrow goes before the label.
  final bool end;

  /// Ascending, then descending, then the list's own order.
  SongSort? get _next => sort?.field != field
      ? (field: field, descending: false)
      : !sort!.descending
      ? (field: field, descending: true)
      : null;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final active = sort?.field == field;
    final color = active ? scheme.onSurface : scheme.onSurfaceVariant;
    final arrow = active
        ? Icon(sort!.descending ? LucideIcons.arrowDown : LucideIcons.arrowUp, size: IconSizes.xsmall, color: color)
        : null;
    final content = icon != null
        ? Icon(icon, size: IconSizes.small, color: color)
        : Text(
            label,
            style: context.text.labelMedium?.copyWith(
              color: color,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              letterSpacing: 0.4,
            ),
          );
    return Tooltip(
      message: 'Sort by ${label.toLowerCase()}',
      child: InkWell(
        borderRadius: Radii.sm,
        onTap: () => onSort(_next),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Space.sm),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: Space.xs,
            children: end ? [?arrow, content] : [content, ?arrow],
          ),
        ),
      ),
    );
  }
}
