import 'package:jewelcase/shared/theme/icon_sizes.dart';
import 'package:jewelcase/shared/theme/radii.dart';
import 'package:jewelcase/shared/theme/spacing.dart';
import 'package:jewelcase/shared/theme/theme_context.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// The heading of a section of a page (a shelf, the artist's discography).
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.trailing, this.onOpen});

  final String title;
  final Widget? trailing;

  /// Makes the title a link ("Albums ›") to the section's full page.
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final heading = Text(title, style: context.text.headlineSmall);
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.md),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: onOpen == null
                  ? heading
                  : InkWell(
                      borderRadius: Radii.sm,
                      onTap: onOpen,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: Space.xxs,
                        children: [
                          heading,
                          Icon(
                            LucideIcons.chevronRight,
                            size: IconSizes.medium,
                            color: context.colors.onSurfaceVariant,
                          ),
                        ],
                      ),
                    ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
