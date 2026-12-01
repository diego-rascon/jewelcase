import 'package:jewelcase/shared/theme/palette.dart';
import 'package:material_ui/material_ui.dart';

/// Drop shadows, by how far the thing floats above the page.
abstract final class Shadows {
  /// Cards resting on the page.
  static const sm = [BoxShadow(color: Palette.shadowLight, blurRadius: 12, offset: Offset(0, 6))];

  /// The floating player.
  static const md = [BoxShadow(color: Palette.shadow, blurRadius: 24, offset: Offset(0, 8))];

  /// Large covers: page headers and Now Playing.
  static const lg = [BoxShadow(color: Palette.shadow, blurRadius: 40, offset: Offset(0, 16))];

  /// A soft colored light around a shape (the login logo).
  static List<BoxShadow> glow(Color color) => [BoxShadow(color: color, blurRadius: 28)];
}
