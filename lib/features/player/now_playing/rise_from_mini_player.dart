import 'package:jewelcase/features/player/widgets/floating_card.dart';
import 'package:jewelcase/shared/theme/color_tokens.dart';
import 'package:jewelcase/shared/theme/palette.dart';
import 'package:material_ui/material_ui.dart';

/// Phones: Now Playing grows out of the mini player. The page rises from the
/// mini player's top edge, carrying a copy of the mini player, and widens from
/// its width to the screen's. The copy fades out as the player fades in, and
/// the app behind dims.
class RiseFromMiniPlayer extends StatelessWidget {
  const RiseFromMiniPlayer({
    super.key,
    required this.progress,
    required this.origin,
    required this.collapsed,
    required this.child,
  });

  final Animation<double> progress;
  final Rect origin;
  final Widget collapsed;
  final Widget child;

  static const _pageFade = Interval(0, 0.35);
  static const _miniPlayerFade = Interval(0.05, 0.3);

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final miniPlayer = IgnorePointer(child: ExcludeSemantics(child: collapsed));
    final cardRadius = FloatingCard.radius.topLeft.x;
    return AnimatedBuilder(
      animation: progress,
      child: child,
      builder: (context, page) {
        final t = progress.value;
        final top = origin.top * (1 - t);
        final left = origin.left * (1 - t);
        final right = size.width - (size.width - origin.right) * (1 - t);
        final radius = Radius.circular(cardRadius * (1 - t));
        final miniPlayerOpacity = 1 - _miniPlayerFade.transform(t);
        return Stack(
          fit: StackFit.expand,
          children: [
            IgnorePointer(
              child: ColoredBox(color: Palette.black.withValues(alpha: Opacities.scrim * t)),
            ),
            // The page keeps its full size, so it never lays out again; the
            // clip narrows it to the mini player's width.
            Transform.translate(
              offset: Offset(0, top),
              child: ClipRRect(
                clipper: _RRectClipper(
                  RRect.fromLTRBAndCorners(left, 0, right, size.height, topLeft: radius, topRight: radius),
                ),
                clipBehavior: t < 1 ? Clip.antiAlias : Clip.none,
                child: Opacity(opacity: _pageFade.transform(t), child: page),
              ),
            ),
            if (miniPlayerOpacity > 0)
              Positioned(
                left: left,
                top: top,
                width: right - left,
                height: origin.height,
                child: Opacity(opacity: miniPlayerOpacity, child: miniPlayer),
              ),
          ],
        );
      },
    );
  }
}

class _RRectClipper extends CustomClipper<RRect> {
  const _RRectClipper(this.rrect);

  final RRect rrect;

  @override
  RRect getClip(Size size) => rrect;

  @override
  bool shouldReclip(_RRectClipper oldClipper) => oldClipper.rrect != rrect;
}
