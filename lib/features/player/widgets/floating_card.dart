import 'package:jewelcase/shared/theme/radii.dart';
import 'package:jewelcase/shared/theme/shadows.dart';
import 'package:jewelcase/shared/theme/spacing.dart';
import 'package:jewelcase/shared/widgets/layout/frosted.dart';
import 'package:material_ui/material_ui.dart';

/// The frosted, shadowed, rounded card the player bar and the mini player
/// float in. Its corners are concentric with a [Radii.sm] cover inset by
/// [artInset].
class FloatingCard extends StatelessWidget {
  const FloatingCard({super.key, required this.height, required this.child, this.padding = EdgeInsets.zero});

  /// How far the mini player's cover sits in from the card's edge.
  static const artInset = Space.sm;

  static const radius = Radii.lg;

  final double height;
  final EdgeInsets padding;
  final Widget? child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(borderRadius: radius, boxShadow: Shadows.md),
    child: Frosted(
      borderRadius: radius,
      child: Container(height: height, padding: padding, child: child),
    ),
  );
}
