import 'package:material_ui/material_ui.dart';

/// Alpha levels. Colors that need one go through [ColorTokens], which applies
/// them to the theme's colors.
abstract final class Opacities {
  static const hover = 0.05;
  static const selected = 0.1;
  static const track = 0.15;
  static const strong = 0.2;
  static const glow = 0.35;
  static const tertiary = 0.5;
  static const scrim = 0.5;
  static const secondary = 0.7;
  static const frosted = 0.7;
}

/// The app's semantic colors on top of Material's, derived from the scheme in
/// scope. Now Playing swaps in white `onSurface` over its art, so the same
/// tokens work there.
extension ColorTokens on ColorScheme {
  /// The fill of a hovered row.
  Color get hoverFill => onSurface.withValues(alpha: Opacities.hover);

  /// [hoverFill] composited onto `surface`: opaque, so it can cover the
  /// hairlines around a row.
  Color get hoverFillOpaque => Color.alphaBlend(hoverFill, surface);

  /// The fill of a selected item (the open section in the sidebar).
  Color get selectedFill => onSurface.withValues(alpha: Opacities.selected);

  /// The fill of a toggled-on button (the open queue).
  Color get toggledFill => onSurface.withValues(alpha: Opacities.strong);

  /// Text and icons one step quieter than `onSurface`.
  Color get secondaryContent => onSurface.withValues(alpha: Opacities.secondary);

  /// Grips, placeholders and other content that should recede.
  Color get tertiaryContent => onSurface.withValues(alpha: Opacities.tertiary);

  /// The hairlines between rows.
  Color get separator => outlineVariant.withValues(alpha: 0.6);
}
