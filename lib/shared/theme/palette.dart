import 'package:material_ui/material_ui.dart';

/// Every raw color in the app. Widgets don't use these directly: they read
/// the theme's [ColorScheme] (built from these in `buildTheme`) and its
/// [ColorTokens]. Only the theme, shadows and scrims refer to them.
abstract final class Palette {
  static const white = Color(0xFFFFFFFF);
  static const black = Color(0xFF000000);

  // Neutral grays, darkest to lightest.
  static const gray950 = Color(0xFF0D0D0D);
  static const gray900 = Color(0xFF161616);
  static const gray850 = Color(0xFF1D1D1D);
  static const gray800 = Color(0xFF222222);
  static const gray750 = Color(0xFF2A2A2A);
  static const gray700 = Color(0xFF343434);
  static const gray500 = Color(0xFF666666);
  static const gray400 = Color(0xFF9B9B9B);
  static const gray300 = Color(0xFFAEAEAE);
  static const gray100 = Color(0xFFE6E6E6);

  /// Apple's systemRed, for errors only.
  static const red = Color(0xFFFF453A);
  static const redDark = Color(0xFF5E1F1B);
  static const redLight = Color(0xFFFFD9D5);

  /// The seed of Now Playing's scheme for art without color.
  static const nowPlayingGray = Color(0xFF2C2C2E);

  static const shadowLight = Color(0x2E000000);
  static const shadow = Color(0x8A000000);

  /// The two ends of the gradient standing in for missing art: muted, and
  /// different for each [seed] so neighbouring placeholders differ.
  static (Color, Color) placeholder(String seed) {
    final hue = (seed.hashCode % 360).abs().toDouble();
    return (
      HSLColor.fromAHSL(1, hue, 0.45, 0.32).toColor(),
      HSLColor.fromAHSL(1, (hue + 40) % 360, 0.5, 0.18).toColor(),
    );
  }

  /// Darkens art so white text on it stays legible, top and bottom.
  static const artScrimTop = Color(0x66000000);
  static const artScrimBottom = Color(0x99000000);
}
