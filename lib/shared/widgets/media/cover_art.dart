import 'package:cached_network_image/cached_network_image.dart';
import 'package:jewelcase/shared/api/subsonic_client.dart';
import 'package:jewelcase/shared/state/session_controller.dart';
import 'package:jewelcase/shared/theme/color_tokens.dart';
import 'package:jewelcase/shared/theme/motion.dart';
import 'package:jewelcase/shared/theme/palette.dart';
import 'package:jewelcase/shared/theme/radii.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Album/artist/playlist artwork with a soft generated placeholder.
class CoverArt extends StatelessWidget {
  const CoverArt({
    super.key,
    required this.id,
    this.size,
    this.radius = Radii.sm,
    this.circle = false,
    this.icon = LucideIcons.disc3,
    this.seed,
  });

  /// Subsonic `coverArt` id, may be null.
  final String? id;

  /// Pixel size to request from the server. Defaults to the laid-out size
  /// times the device pixel ratio; either way it is snapped to
  /// [SubsonicClient.coverSizes].
  final int? size;
  final BorderRadius radius;
  final bool circle;
  final IconData icon;

  /// Used to pick the placeholder gradient when there is no art.
  final String? seed;

  @override
  Widget build(BuildContext context) {
    final client = context.select<SessionController, SubsonicClient?>((s) => s.clientOrNull);
    final placeholder = _Placeholder(seed: seed ?? id ?? '', icon: icon);
    Widget child = placeholder;
    if (id != null && client != null) {
      child = LayoutBuilder(
        builder: (context, c) {
          final pixels =
              size ?? (c.maxWidth.isFinite ? c.maxWidth * MediaQuery.devicePixelRatioOf(context) : _defaultPixels);
          return CachedNetworkImage(
            imageUrl: client.coverUrl(id!, size: pixels),
            cacheKey: client.coverCacheKey(id!, pixels),
            fit: BoxFit.cover,
            fadeInDuration: Motion.fast,
            fadeOutDuration: Duration.zero,
            placeholder: (_, _) => placeholder,
            errorWidget: (_, _, _) => placeholder,
          );
        },
      );
    }
    return AspectRatio(
      aspectRatio: 1,
      child: circle ? ClipOval(child: child) : ClipRRect(borderRadius: radius, child: child),
    );
  }
}

/// The size fetched when nothing gives one.
const _defaultPixels = 400;

/// Image provider for the same artwork, for color extraction & backgrounds.
ImageProvider? coverProvider(BuildContext context, String? id, {int size = _defaultPixels}) {
  final client = context.read<SessionController>().clientOrNull;
  if (id == null || client == null) return null;
  return CachedNetworkImageProvider(client.coverUrl(id, size: size), cacheKey: client.coverCacheKey(id, size));
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.seed, required this.icon});

  final String seed;
  final IconData icon;

  /// The icon's size relative to the art.
  static const _iconScale = 0.36;

  @override
  Widget build(BuildContext context) {
    final (a, b) = Palette.placeholder(seed);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [a, b], begin: Alignment.topLeft, end: Alignment.bottomRight),
      ),
      child: LayoutBuilder(
        builder: (context, c) => Center(
          child: Icon(
            icon,
            size: c.maxWidth * _iconScale,
            color: Palette.white.withValues(alpha: Opacities.tertiary),
          ),
        ),
      ),
    );
  }
}
