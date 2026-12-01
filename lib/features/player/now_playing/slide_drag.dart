import 'dart:async';

import 'package:jewelcase/features/player/now_playing/now_playing_route.dart';
import 'package:jewelcase/shared/theme/motion.dart';
import 'package:material_ui/material_ui.dart';

/// A vertical drag that moves Now Playing's slide with the finger, then
/// settles it fully open or closed (popping the route) on release.
class SlideDrag {
  SlideDrag._(this._route, this._height) : _navigator = _route.navigator! {
    _navigator.didStartUserGesture();
  }

  /// Pushes Now Playing at its closed position, for a drag up from the mini
  /// player.
  factory SlideDrag.open(BuildContext context, NowPlayingRoute route) {
    unawaited(Navigator.of(context, rootNavigator: true).push(route));
    // Take over from the push animation, which started on push.
    route.slide.value = _minSlide;
    return SlideDrag._(route, route.travel(context));
  }

  /// Takes hold of the open Now Playing page that [context] is in, if any.
  static SlideDrag? close(BuildContext context) {
    final route = ModalRoute.of(context);
    if (route is! NowPlayingRoute || !route.isCurrent) return null;
    return SlideDrag._(route, route.travel(context));
  }

  /// The lowest a drag takes the slide. Never exactly 0: popping a route
  /// that's already dismissed changes no status, so it would never be removed.
  static const _minSlide = 0.001;

  /// A release faster than this (px/s) settles in its direction.
  static const _flingVelocity = 500.0;

  final NowPlayingRoute _route;
  final NavigatorState _navigator;
  final double _height;

  void update(DragUpdateDetails d) =>
      _route.slide.value = (_route.slide.value - d.primaryDelta! / _height).clamp(_minSlide, 1.0);

  /// Settles open on a fling up or past halfway, closed otherwise.
  void end(double velocity) {
    final slide = _route.slide;
    final open = velocity.abs() > _flingVelocity ? velocity < 0 : slide.value > 0.5;
    final duration = Motion.slow * (open ? 1 - slide.value : slide.value);
    if (!open && _route.isCurrent) _navigator.pop();
    final settle = open
        ? slide.animateTo(1, duration: duration, curve: Motion.enter)
        : slide.animateBack(0, duration: duration, curve: Motion.enter);
    // Ending the gesture once settled lets hero flights finish where they landed.
    settle.whenCompleteOrCancel(_navigator.didStopUserGesture);
  }
}
