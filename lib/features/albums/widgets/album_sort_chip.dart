import 'package:jewelcase/shared/menus/action_menu.dart';
import 'package:jewelcase/shared/models/album_sort.dart';
import 'package:jewelcase/shared/theme/icon_sizes.dart';
import 'package:jewelcase/shared/theme/spacing.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// The Albums screen's sort, as a chip that opens a select.
class AlbumSortChip extends StatelessWidget {
  const AlbumSortChip({super.key, required this.sort, required this.onChanged});

  /// The sorts offered, in menu order.
  static const sorts = [
    AlbumSort.alphabeticalByArtist,
    AlbumSort.alphabeticalByName,
    AlbumSort.byYear,
    AlbumSort.recent,
    AlbumSort.newest,
  ];

  final AlbumSort sort;
  final ValueChanged<AlbumSort> onChanged;

  @override
  Widget build(BuildContext context) => ActionChip(
    tooltip: 'Sort by',
    avatar: const Icon(LucideIcons.arrowDownWideNarrow),
    label: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: Space.xs,
      children: [
        Text(sort.label),
        const Icon(LucideIcons.chevronDown, size: IconSizes.small),
      ],
    ),
    onPressed: () async {
      final picked = await pickChoice(context, choices: sorts, selected: sort, label: (s) => s.label);
      if (picked != null && picked != sort) onChanged(picked);
    },
  );
}
