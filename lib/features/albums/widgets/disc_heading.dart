import 'package:jewelcase/shared/theme/icon_sizes.dart';
import 'package:jewelcase/shared/theme/spacing.dart';
import 'package:jewelcase/shared/theme/theme_context.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// The heading above each disc's songs on a multi-disc album.
class DiscHeading extends StatelessWidget {
  const DiscHeading({super.key, required this.disc});

  final int disc;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(Space.rowInset, Space.lg, Space.rowInset, Space.xs),
    child: Row(
      spacing: Space.sm,
      children: [
        Icon(LucideIcons.disc3, size: IconSizes.small, color: context.colors.onSurfaceVariant),
        Text('Disc $disc', style: context.text.titleSmall),
      ],
    ),
  );
}
