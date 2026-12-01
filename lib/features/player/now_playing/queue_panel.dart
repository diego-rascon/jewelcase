import 'package:jewelcase/features/player/queue/queue_view.dart';
import 'package:jewelcase/shared/theme/color_tokens.dart';
import 'package:jewelcase/shared/theme/palette.dart';
import 'package:jewelcase/shared/theme/radii.dart';
import 'package:jewelcase/shared/theme/spacing.dart';
import 'package:jewelcase/shared/theme/theme_context.dart';
import 'package:material_ui/material_ui.dart';

/// The wide layout's queue: a floating card along the right edge.
class QueuePanel extends StatelessWidget {
  const QueuePanel({super.key, required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.fromLTRB(0, Space.md, Space.md, Space.md),
    decoration: BoxDecoration(
      color: Palette.black.withValues(alpha: Opacities.strong),
      borderRadius: Radii.xl,
      border: Border.all(color: context.colors.selectedFill),
    ),
    clipBehavior: Clip.antiAlias,
    child: QueueView(onClose: onClose),
  );
}
