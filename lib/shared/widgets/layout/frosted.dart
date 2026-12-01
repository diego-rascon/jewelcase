import 'dart:ui' show ImageFilter;

import 'package:jewelcase/shared/theme/color_tokens.dart';
import 'package:jewelcase/shared/theme/theme_context.dart';
import 'package:material_ui/material_ui.dart';

/// Where a [Frosted] draws the sidebar's hairline edge.
enum FrostedEdge {
  none,

  /// All the way around, following its shape.
  around,

  /// Along its top only, as on the phone tab bar.
  top,
}

/// The frosted material of the floating player and the phone tab bar: what's
/// behind it blurred, under a slightly see-through fill in the sidebar's color
/// and edge.
///
/// Rounded by [borderRadius] (a rectangle when it is zero), or a circle when
/// it is null.
class Frosted extends StatelessWidget {
  const Frosted({super.key, this.borderRadius, this.edge = FrostedEdge.around, required this.child})
    : assert(borderRadius != null || edge != FrostedEdge.top, 'A circle has no top edge');

  static const _blur = 30.0;

  final BorderRadius? borderRadius;
  final FrostedEdge edge;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final circle = borderRadius == null;
    final side = BorderSide(color: scheme.outlineVariant);
    final blurred = BackdropFilter.grouped(
      filter: ImageFilter.blur(sigmaX: _blur, sigmaY: _blur),
      child: DecoratedBox(
        decoration: BoxDecoration(
          // The sidebar's color, so the chrome reads as one material, thin
          // enough for what's behind to show through.
          color: scheme.surfaceContainerLow.withValues(alpha: Opacities.frosted),
          shape: circle ? BoxShape.circle : BoxShape.rectangle,
          // The clip below already rounds the fill; a one-sided border can't
          // take a radius, so only the full outline needs it.
          borderRadius: edge == FrostedEdge.around ? borderRadius : null,
          border: switch (edge) {
            FrostedEdge.none => null,
            FrostedEdge.around => Border.fromBorderSide(side),
            FrostedEdge.top => Border(top: side),
          },
        ),
        child: child,
      ),
    );
    return circle ? ClipOval(child: blurred) : ClipRRect(borderRadius: borderRadius!, child: blurred);
  }
}
