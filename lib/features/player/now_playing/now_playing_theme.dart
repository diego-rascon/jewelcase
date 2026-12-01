import 'package:jewelcase/shared/theme/color_tokens.dart';
import 'package:jewelcase/shared/theme/palette.dart';
import 'package:material_ui/material_ui.dart';

/// Now Playing's colors: the art's scheme ([accent]), or a gray one for art
/// without real color, with white content over the darkened art. Widgets in
/// Now Playing use the usual scheme tokens and get these.
ThemeData nowPlayingTheme(ThemeData base, ColorScheme? accent) {
  final scheme =
      (accent ??
              ColorScheme.fromSeed(
                seedColor: Palette.nowPlayingGray,
                brightness: Brightness.dark,
                dynamicSchemeVariant: DynamicSchemeVariant.monochrome,
              ))
          .copyWith(
            onSurface: Palette.white,
            onSurfaceVariant: Palette.white.withValues(alpha: Opacities.secondary),
          );
  return base.copyWith(
    colorScheme: scheme,
    iconTheme: const IconThemeData(color: Palette.white),
  );
}

/// The queue sheet's color on phones: the scheme's container color, deepened.
Color nowPlayingSheetColor(ColorScheme scheme) => Color.lerp(scheme.primaryContainer, Palette.black, 0.6)!;
