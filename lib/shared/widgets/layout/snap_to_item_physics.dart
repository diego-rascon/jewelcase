import 'package:material_ui/material_ui.dart';

/// Where a scroll heading for [projected] should settle so it lines up with
/// an item: the nearest multiple of [extent] (an item and its gap), within
/// [min]..[max]. The end stays reachable even when it isn't on a multiple.
double snapOffset(double projected, double extent, double min, double max) =>
    ((projected / extent).round() * extent).clamp(min, max);

/// Ends every fling or drag of a horizontal list lined up with an item
/// instead of partway through one. A fling still travels as far as it would
/// freely, then eases into the nearest item.
class SnapToItemPhysics extends ScrollPhysics {
  const SnapToItemPhysics({required this.extent, super.parent});

  /// The distance from one item's start to the next one's.
  final double extent;

  @override
  SnapToItemPhysics applyTo(ScrollPhysics? ancestor) =>
      SnapToItemPhysics(extent: extent, parent: buildParent(ancestor));

  @override
  Simulation? createBallisticSimulation(ScrollMetrics position, double velocity) {
    // Overscrolled (bouncing platforms): let the parent spring back first.
    if (position.outOfRange || extent <= 0) return super.createBallisticSimulation(position, velocity);
    final tolerance = toleranceFor(position);
    // Where the platform's own fling would stop.
    final free = super.createBallisticSimulation(position, velocity);
    final projected = free == null ? position.pixels : free.x(double.maxFinite);
    final target = snapOffset(projected, extent, position.minScrollExtent, position.maxScrollExtent);
    if ((target - position.pixels).abs() < tolerance.distance) return null;
    return ScrollSpringSimulation(spring, position.pixels, target, velocity, tolerance: tolerance);
  }
}
