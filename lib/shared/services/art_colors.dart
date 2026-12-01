import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:jewelcase/shared/theme/art_palette.dart';
import 'package:jewelcase/shared/widgets/media/cover_art.dart';
import 'package:material_color_utilities/material_color_utilities.dart';
import 'package:material_ui/material_ui.dart';

/// Extracts an [ArtPalette] from album art (cached), for the Now Playing
/// backdrop and the album and playlist page headers. The rest of the app
/// stays neutral.
abstract final class ArtColors {
  static const _maxCached = 64;
  static const _timeout = Duration(seconds: 10);

  /// The cover size sampled: small, since only its colors matter.
  static const _sampleSize = 150;
  static const _maxColors = 128;

  /// Insertion-ordered, oldest first.
  static final _cache = <String, ArtPalette>{};

  static ArtPalette? cached(String? coverId) => coverId == null ? null : _cache[coverId];

  static Future<ArtPalette?> resolve(BuildContext context, String? coverId) async {
    if (coverId == null) return null;
    final hit = _cache[coverId];
    if (hit != null) return hit;
    final provider = coverProvider(context, coverId, size: _sampleSize);
    if (provider == null) return null;
    try {
      final rgba = await _rgba(provider);
      // Quantizing is the expensive part: off the UI thread, so Now Playing
      // doesn't stutter as it opens.
      final population = await Isolate.run(() => _quantize(rgba));
      final palette = ArtPalette.fromPopulation(population);
      _cache[coverId] = palette;
      if (_cache.length > _maxCached) _cache.remove(_cache.keys.first);
      return palette;
    } catch (_) {
      // Not cached: the art may load next time.
      return null;
    }
  }

  static Future<Map<int, int>> _quantize(Uint8List rgba) async {
    final argb = [
      for (var i = 0; i + 3 < rgba.length; i += 4)
        (rgba[i + 3] << 24) | (rgba[i] << 16) | (rgba[i + 1] << 8) | rgba[i + 2],
    ];
    return (await QuantizerCelebi().quantize(argb, _maxColors)).colorToCount;
  }

  /// The image's pixels as RGBA bytes.
  static Future<Uint8List> _rgba(ImageProvider provider) async {
    final done = Completer<ui.Image>();
    final stream = provider.resolve(ImageConfiguration.empty);
    late final ImageStreamListener listener;
    listener = ImageStreamListener(
      (info, _) {
        stream.removeListener(listener);
        if (!done.isCompleted) done.complete(info.image);
      },
      onError: (e, st) {
        stream.removeListener(listener);
        if (!done.isCompleted) done.completeError(e, st);
      },
    );
    stream.addListener(listener);
    final image = await done.future.timeout(
      _timeout,
      onTimeout: () {
        stream.removeListener(listener);
        throw TimeoutException('Cover art took too long to load');
      },
    );
    final bytes = await image.toByteData();
    if (bytes == null) throw StateError('Cover art has no pixel data');
    return bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes);
  }
}
