import 'package:material_ui/material_ui.dart';

/// Corner radii. Pick by the size of the thing being rounded: small art and
/// rows get [sm], cards [md], floating panels [lg] and [xl].
abstract final class Radii {
  /// Tiny art beside a label (the sidebar's playlist covers).
  static const xs = BorderRadius.all(Radius.circular(4));

  /// Row covers, rows of menus and the sidebar, inline links.
  static const sm = BorderRadius.all(Radius.circular(8));

  /// Cards, song rows, list tiles, text fields, popup menus, page covers.
  static const md = BorderRadius.all(Radius.circular(12));

  /// The floating player, settings groups, Now Playing's art.
  static const lg = BorderRadius.all(Radius.circular(16));

  /// Sheets and the Now Playing queue panel.
  static const xl = BorderRadius.all(Radius.circular(20));

  /// Fully round ends: chips, pills, the Play button.
  static const full = BorderRadius.all(Radius.circular(999));

  /// [xl]'s radius, for shapes rounded on one side only (sheets).
  static const sheet = 20.0;
}
