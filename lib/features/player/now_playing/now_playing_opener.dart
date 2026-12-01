import 'dart:async';

import 'package:jewelcase/features/player/now_playing/now_playing_route.dart';
import 'package:jewelcase/features/player/now_playing/slide_drag.dart';
import 'package:material_ui/material_ui.dart';

/// The mini player: opens Now Playing when [child] is tapped, or follows a
/// drag up so the player grows out of it under the finger.
///
/// The player draws its own copy of [child] while it rises, so [child] hides
/// until the player has closed again, and must stay current by itself (it's
/// built once more inside the player, from the same widget).
class NowPlayingOpener extends StatefulWidget {
  const NowPlayingOpener({super.key, required this.child});

  final Widget child;

  @override
  State<NowPlayingOpener> createState() => _NowPlayingOpenerState();
}

class _NowPlayingOpenerState extends State<NowPlayingOpener> {
  SlideDrag? _drag;

  /// The player this opened, until it has closed again.
  NowPlayingRoute? _route;

  @override
  void dispose() {
    _route?.slide.removeStatusListener(_onSlide);
    super.dispose();
  }

  NowPlayingRoute _newRoute() {
    final box = context.findRenderObject()! as RenderBox;
    final route = NowPlayingRoute(
      showQueue: false,
      origin: box.localToGlobal(Offset.zero) & box.size,
      collapsed: widget.child,
    );
    _route?.slide.removeStatusListener(_onSlide);
    setState(() => _route = route);
    return route;
  }

  void _open() {
    final route = _newRoute();
    unawaited(Navigator.of(context, rootNavigator: true).push(route));
    route.slide.addStatusListener(_onSlide);
  }

  void _startDrag() {
    final route = _newRoute();
    _drag = SlideDrag.open(context, route);
    route.slide.addStatusListener(_onSlide);
  }

  void _onSlide(AnimationStatus status) {
    if (status != AnimationStatus.dismissed) return;
    _route?.slide.removeStatusListener(_onSlide);
    if (mounted) setState(() => _route = null);
  }

  void _end(double velocity) {
    _drag?.end(velocity);
    _drag = null;
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: _open,
    onVerticalDragUpdate: (d) {
      // Only a drag up opens the player; one that starts downwards is ignored.
      if (_drag == null && d.primaryDelta! < 0) _startDrag();
      _drag?.update(d);
    },
    onVerticalDragEnd: (d) => _end(d.primaryVelocity ?? 0),
    onVerticalDragCancel: () => _end(0),
    child: Opacity(opacity: _route == null ? 1 : 0, child: widget.child),
  );
}
