import 'package:jewelcase/shared/theme/icon_sizes.dart';
import 'package:jewelcase/shared/theme/palette.dart';
import 'package:jewelcase/shared/widgets/icons/filled_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Draws a [FilledIconData] filled, or as its plain outline glyph when
/// [filled] is false (for a toggle such as the favorite star). Like [Icon],
/// it takes its size, color and opacity from the ambient [IconTheme], so it
/// works inside an [IconButton], and stays that size centered when its
/// parent forces a bigger box (a cover overlay).
class FilledIcon extends StatelessWidget {
  const FilledIcon(this.icon, {super.key, this.filled = true, this.size, this.color});

  final FilledIconData icon;
  final bool filled;
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    if (!filled) return Icon(icon.outline, size: size, color: color);
    final theme = IconTheme.of(context);
    final s = size ?? theme.size ?? IconSizes.large;
    var c = color ?? theme.color ?? Palette.white;
    final opacity = theme.opacity ?? 1;
    if (opacity != 1) c = c.withValues(alpha: c.a * opacity);
    return SizedBox.square(
      dimension: s,
      child: Center(
        child: CustomPaint(size: Size.square(s), painter: _FilledIconPainter(icon.path, c)),
      ),
    );
  }
}

class _FilledIconPainter extends CustomPainter {
  const _FilledIconPainter(this.path, this.color);

  /// Lucide's grid and stroke width.
  static const _grid = 24.0;
  static const _stroke = 2.0;

  final Path path;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / _grid);
    final paint = Paint()..color = color;
    canvas.drawPath(path, paint);
    paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_FilledIconPainter old) => old.path != path || old.color != color;
}
