import 'dart:math' as math;

import 'package:material_color_utilities/material_color_utilities.dart';
import 'package:material_ui/material_ui.dart';

/// The colors a cover lends the UI around it.
@immutable
class ArtPalette {
  const ArtPalette({this.accent, required this.glow});

  /// From a quantized cover ([QuantizerResult.colorToCount]).
  factory ArtPalette.fromPopulation(Map<int, int> population) {
    final accent = pickAccent(population);
    return ArtPalette(
      accent: accent == null ? null : schemeForAccent(accent),
      glow: accent == null ? neutralGlow(population) : accentGlow(accent),
    );
  }

  /// A dark scheme around the art's accent color, or `null` for art with no
  /// real color, which keeps the app's neutral (white) accents.
  final ColorScheme? accent;

  /// The light the art casts behind it: its accent, or for colorless art the
  /// average color of its lit parts ([neutralGlow]). Transparent for dark
  /// colorless art.
  final Color glow;
}

/// The art's accent: its most prominent real color, from a quantized
/// [population] (ARGB color → pixel count). `null` when the art has none.
///
/// Material's own scoring ([ColorScheme.fromImageProvider]) weighs every
/// color by how much of the image it covers, so a large near-black or
/// near-white area with a faint tint from compression noise outranks a
/// smaller, truly colorful one: a black cover with gold in it comes out pink.
/// So near-black, near-white and grayish colors are dropped first, and art
/// that's (almost) all of those has no accent and keeps the neutral look.
int? pickAccent(Map<int, int> population) {
  var total = 0;
  var colorfulTotal = 0;
  final colorful = <int, int>{};
  for (final MapEntry(key: argb, value: count) in population.entries) {
    total += count;
    final hct = Hct.fromInt(argb);
    if (hct.tone < _minTone || hct.tone > _maxTone || hct.chroma < _minChroma) continue;
    colorful[argb] = count;
    colorfulTotal += count;
  }
  if (total == 0 || colorfulTotal / total < _minColorfulShare) return null;
  final best = Score.score(colorful, desired: 1, fallbackColorARGB: 0).first;
  return best == 0 ? null : best;
}

const _minTone = 10.0;
const _maxTone = 90.0;
const _minChroma = 16.0;

/// How much of the art must be colorful for it to have an accent.
const _minColorfulShare = 0.01;

/// The lowest chroma an accent is shown with, so a muted one still reads as
/// a color next to the neutral UI.
const _minAccentChroma = 32.0;

/// Colorless art glows with the average color of its lit parts (tone at
/// least [_litTone]), faint tint and all: a white cover glows white, a sepia
/// one warm beige. Lifted to [_minGlowTone] so it shows against the dark
/// page. Transparent when under [_minLitShare] of the art is lit.
Color neutralGlow(Map<int, int> population) {
  var total = 0;
  var lit = 0;
  var r = 0.0, g = 0.0, b = 0.0;
  for (final MapEntry(key: argb, value: count) in population.entries) {
    total += count;
    if (Hct.fromInt(argb).tone < _litTone) continue;
    lit += count;
    r += (argb >> 16 & 0xFF) * count;
    g += (argb >> 8 & 0xFF) * count;
    b += (argb & 0xFF) * count;
  }
  if (total == 0 || lit / total < _minLitShare) return Colors.transparent;
  final average = Color.fromARGB(255, (r / lit).round(), (g / lit).round(), (b / lit).round());
  final hct = Hct.fromInt(average.toARGB32());
  return hct.tone >= _minGlowTone ? average : Color(Hct.from(hct.hue, hct.chroma, _minGlowTone).toInt());
}

const _litTone = 20.0;
const _minLitShare = 0.15;

/// The accent, lifted to at least [_minGlowTone] so a dark one still shows
/// against the dark page.
Color accentGlow(int accent) {
  final hct = Hct.fromInt(accent);
  return Color(Hct.from(hct.hue, math.max(hct.chroma, _minAccentChroma), math.max(hct.tone, _minGlowTone)).toInt());
}

const _minGlowTone = 40.0;

/// A dark scheme that keeps [accent]'s hue and (at least [_minAccentChroma])
/// its chroma, rather than exaggerating it as the vibrant variant does.
ColorScheme schemeForAccent(int accent) {
  final hct = Hct.fromInt(accent);
  final seed = Hct.from(hct.hue, math.max(hct.chroma, _minAccentChroma), hct.tone);
  return ColorScheme.fromSeed(
    seedColor: Color(seed.toInt()),
    brightness: Brightness.dark,
    dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
  );
}
