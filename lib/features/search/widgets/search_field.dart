import 'package:jewelcase/shared/theme/icon_sizes.dart';
import 'package:jewelcase/shared/theme/radii.dart';
import 'package:jewelcase/shared/theme/sizes.dart';
import 'package:jewelcase/shared/theme/spacing.dart';
import 'package:jewelcase/shared/theme/theme_context.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// The search box: 40px tall, with small icons in 40px slots, and a clear
/// button once there's text.
class SearchField extends StatelessWidget {
  const SearchField({super.key, required this.controller, required this.focusNode, required this.onChanged});

  static const _slot = BoxConstraints(minWidth: Sizes.button, minHeight: Sizes.button);

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: Sizes.fieldMaxWidth),
    child: ListenableBuilder(
      listenable: controller,
      builder: (context, _) => TextField(
        controller: controller,
        focusNode: focusNode,
        autofocus: true,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        style: context.text.bodyMedium,
        decoration: InputDecoration(
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.md),
          border: const OutlineInputBorder(borderRadius: Radii.md, borderSide: BorderSide.none),
          hintText: 'Artists, albums, songs',
          prefixIcon: const Icon(LucideIcons.search, size: IconSizes.small),
          prefixIconConstraints: _slot,
          suffixIconConstraints: _slot,
          suffixIcon: controller.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Clear',
                  visualDensity: VisualDensity.compact,
                  iconSize: IconSizes.small,
                  icon: const Icon(LucideIcons.x),
                  onPressed: () {
                    controller.clear();
                    onChanged('');
                    focusNode.requestFocus();
                  },
                ),
        ),
      ),
    ),
  );
}
