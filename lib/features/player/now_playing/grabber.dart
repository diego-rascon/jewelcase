import 'package:jewelcase/shared/theme/color_tokens.dart';
import 'package:jewelcase/shared/theme/radii.dart';
import 'package:jewelcase/shared/theme/spacing.dart';
import 'package:jewelcase/shared/theme/theme_context.dart';
import 'package:material_ui/material_ui.dart';

/// A full-width handle with a pill: closes the player or the queue sheet.
class Grabber extends StatelessWidget {
  const Grabber({super.key, required this.label, required this.onTap, this.height = Space.xxxl});

  static const _pill = Size(36, 5);

  final String label;
  final VoidCallback onTap;
  final double height;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: height,
        child: Center(
          child: Container(
            width: _pill.width,
            height: _pill.height,
            decoration: BoxDecoration(color: context.colors.tertiaryContent, borderRadius: Radii.full),
          ),
        ),
      ),
    ),
  );
}
