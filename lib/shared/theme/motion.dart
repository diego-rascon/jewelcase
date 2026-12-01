import 'package:material_ui/material_ui.dart';

/// Animation durations and curves. Every animation uses one of these.
abstract final class Motion {
  /// Hover and focus feedback, fades, icon swaps, popups.
  static const fast = Duration(milliseconds: 150);

  /// Panels sliding, content switching, size changes.
  static const medium = Duration(milliseconds: 250);

  /// Page-sized moves (Now Playing opening, a drag settling) and art tints.
  static const slow = Duration(milliseconds: 400);

  /// The blurred art behind Now Playing cross-fading between songs.
  static const crossfade = Duration(milliseconds: 600);

  /// Things arriving or growing.
  static const enter = Curves.easeOutCubic;

  /// Things leaving or shrinking.
  static const exit = Curves.easeInCubic;
}
