import 'dart:async';

import 'package:jewelcase/features/player/now_playing/now_playing_screen.dart';
import 'package:jewelcase/features/player/now_playing/rise_from_mini_player.dart';
import 'package:jewelcase/shared/platform/window_layout.dart';
import 'package:jewelcase/shared/theme/motion.dart';
import 'package:material_ui/material_ui.dart';

/// The cover's hero between the player bar and Now Playing.
const nowPlayingHeroTag = 'now-playing-art';

void openNowPlaying(BuildContext context, {bool showQueue = false}) {
  unawaited(Navigator.of(context, rootNavigator: true).push(NowPlayingRoute(showQueue: showQueue)));
}

/// Slides Now Playing up over the app. A drag can drive the slide directly
/// (see `SlideDrag`), so the player follows the finger.
///
/// Opened from the mini player ([origin] and [collapsed] given), it grows out
/// of the mini player on phones instead (see [RiseFromMiniPlayer]).
class NowPlayingRoute extends PageRoute<void> {
  NowPlayingRoute({required this.showQueue, this.origin, this.collapsed});

  final bool showQueue;

  /// Where the mini player sits on screen, and the mini player itself.
  final Rect? origin;
  final Widget? collapsed;

  /// The slide's position: 0 is closed, 1 is fully up.
  AnimationController get slide => controller!;

  /// Settles the slide with a curve; a drag moves it linearly instead.
  CurvedAnimation? _curved;

  bool _risesFromMiniPlayer(BuildContext context) => origin != null && collapsed != null && !context.layout.wide;

  /// How far the page's top edge travels between closed and open, so a drag
  /// can move it 1:1 with the finger.
  double travel(BuildContext context) =>
      _risesFromMiniPlayer(context) ? origin!.top : MediaQuery.sizeOf(context).height;

  /// The hero controller puts a new page offstage for its first frame, to
  /// measure where its heroes land. Rising from the mini player has no hero,
  /// and the mini player hides while the page covers it, so that frame would
  /// blink the mini player away.
  @override
  set offstage(bool value) => super.offstage = value && origin == null;

  @override
  void dispose() {
    _curved?.dispose();
    super.dispose();
  }

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  @override
  Duration get transitionDuration => Motion.slow;

  @override
  Duration get reverseTransitionDuration => Motion.medium;

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) =>
      NowPlayingScreen(initiallyShowQueue: showQueue);

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    // A drag moves the page 1:1 with the finger, and settles it with its own curve.
    final progress = navigator!.userGestureInProgress
        ? animation
        : _curved ??= CurvedAnimation(parent: animation, curve: Motion.enter, reverseCurve: Motion.exit);
    if (_risesFromMiniPlayer(context)) {
      return RiseFromMiniPlayer(progress: progress, origin: origin!, collapsed: collapsed!, child: child);
    }
    return SlideTransition(
      position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(progress),
      child: child,
    );
  }
}
