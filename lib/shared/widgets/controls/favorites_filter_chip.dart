import 'package:jewelcase/shared/theme/theme_context.dart';
import 'package:jewelcase/shared/widgets/icons/filled_icon.dart';
import 'package:jewelcase/shared/widgets/icons/filled_icons.dart';
import 'package:material_ui/material_ui.dart';

/// "Favorites" toggle for filtering a library list down to starred items.
class FavoritesFilterChip extends StatelessWidget {
  const FavoritesFilterChip({super.key, required this.selected, required this.onSelected});

  final bool selected;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    // The default label and icon colors are too light on the selected fill.
    final fg = selected ? scheme.onPrimary : scheme.onSurface;
    return FilterChip(
      // The label's glyphs sit below the center of its line box, so the star
      // drops 1px to line up with the text optically.
      avatar: Transform.translate(
        offset: const Offset(0, 1),
        child: FilledIcon(FilledIcons.star, filled: selected, color: selected ? scheme.onPrimary : scheme.primary),
      ),
      label: const Text('Favorites'),
      labelStyle: context.text.labelLarge?.copyWith(color: fg, fontWeight: selected ? FontWeight.w700 : null),
      selected: selected,
      showCheckmark: false,
      onSelected: onSelected,
    );
  }
}
