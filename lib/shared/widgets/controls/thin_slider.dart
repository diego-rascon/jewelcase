import 'package:jewelcase/shared/theme/color_tokens.dart';
import 'package:jewelcase/shared/theme/motion.dart';
import 'package:jewelcase/shared/theme/theme_context.dart';
import 'package:jewelcase/shared/utils/format.dart';
import 'package:jewelcase/shared/widgets/controls/hoverable.dart';
import 'package:material_ui/material_ui.dart';

/// A thin, round-ended bar with no handle, for playback progress and volume.
///
/// With [onChangeEnd] it's interactive: it thickens on hover and while
/// dragged, and a click or horizontal drag sets it. The drag position is held
/// locally while scrubbing, so the bar doesn't jump back to a [value] that
/// hasn't caught up yet.
class ThinSlider extends StatefulWidget {
  const ThinSlider({
    super.key,
    required this.value,
    this.onChanged,
    this.onChangeEnd,
    this.color,
    this.thickness = 2,
    this.activeThickness = 4,
    this.hitHeight = 12,
  });

  /// Bolder, for Now Playing's seek and volume bars.
  const ThinSlider.large({super.key, required this.value, this.onChanged, this.onChangeEnd, this.color})
    : thickness = 4,
      activeThickness = 8,
      hitHeight = 28;

  /// How far the keyboard and accessibility actions move the value.
  static const _step = 0.05;

  /// From 0 to 1.
  final double value;

  /// Called as a drag moves, with the fraction under the pointer.
  final ValueChanged<double>? onChanged;

  /// Called with the chosen fraction on a click or at the end of a drag.
  /// Without it, the bar only shows [value].
  final ValueChanged<double>? onChangeEnd;

  /// Defaults to the theme's primary color; the track is a faint version of it.
  final Color? color;

  final double thickness;

  /// The thickness on hover and while dragged.
  final double activeThickness;

  /// The height of the area that takes clicks and drags, taller than the bar
  /// so it's easy to grab.
  final double hitHeight;

  @override
  State<ThinSlider> createState() => _ThinSliderState();
}

class _ThinSliderState extends State<ThinSlider> {
  /// The fraction under the pointer while dragging.
  double? _drag;

  void _move(double f) {
    setState(() => _drag = f);
    widget.onChanged?.call(f);
  }

  void _end() {
    final f = _drag;
    setState(() => _drag = null);
    if (f != null) widget.onChangeEnd?.call(f);
  }

  void _cancel() => setState(() => _drag = null);

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? context.colors.primary;
    final value = (_drag ?? widget.value).clamp(0.0, 1.0);

    Widget bar(bool hovered) => TweenAnimationBuilder<double>(
      tween: Tween(end: hovered || _drag != null ? widget.activeThickness : widget.thickness),
      duration: Motion.fast,
      builder: (context, height, _) => LinearProgressIndicator(
        value: value,
        minHeight: height,
        borderRadius: BorderRadius.circular(height / 2),
        color: color,
        backgroundColor: color.withValues(alpha: Opacities.track),
      ),
    );
    final onChangeEnd = widget.onChangeEnd;
    if (onChangeEnd == null) return bar(false);

    // A slider that can step must also say what it steps to, or the
    // semantics tree fails to build (an assertion on every frame).
    final up = (value + ThinSlider._step).clamp(0.0, 1.0);
    final down = (value - ThinSlider._step).clamp(0.0, 1.0);
    return Semantics(
      slider: true,
      value: formatPercent(value),
      increasedValue: formatPercent(up),
      decreasedValue: formatPercent(down),
      onIncrease: () => onChangeEnd(up),
      onDecrease: () => onChangeEnd(down),
      child: LayoutBuilder(
        builder: (context, constraints) {
          double fraction(Offset local) => (local.dx / constraints.maxWidth).clamp(0.0, 1.0);
          return Hoverable(
            cursor: SystemMouseCursors.click,
            builder: (context, hovered, _) => GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapUp: (d) => onChangeEnd(fraction(d.localPosition)),
              onHorizontalDragStart: (d) => _move(fraction(d.localPosition)),
              onHorizontalDragUpdate: (d) => _move(fraction(d.localPosition)),
              onHorizontalDragEnd: (_) => _end(),
              onHorizontalDragCancel: _cancel,
              child: SizedBox(
                height: widget.hitHeight,
                child: Center(child: bar(hovered)),
              ),
            ),
          );
        },
      ),
    );
  }
}
