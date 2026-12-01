import 'dart:async';

import 'package:jewelcase/shared/actions/guarded.dart';
import 'package:jewelcase/shared/state/player_controller.dart';
import 'package:jewelcase/shared/theme/color_tokens.dart';
import 'package:jewelcase/shared/theme/theme_context.dart';
import 'package:jewelcase/shared/utils/format.dart';
import 'package:jewelcase/shared/widgets/controls/thin_slider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Now Playing's seek bar with elapsed / remaining labels. While scrubbing,
/// the labels follow the drag rather than the playing position.
class SeekBar extends StatefulWidget {
  const SeekBar({super.key});

  @override
  State<SeekBar> createState() => _SeekBarState();
}

class _SeekBarState extends State<SeekBar> {
  /// Where the drag would seek to.
  Duration? _drag;

  @override
  Widget build(BuildContext context) {
    final player = context.read<PlayerController>();
    final total = context.select<PlayerController, Duration>((p) => p.duration);
    final labelStyle = context.text.labelSmall?.copyWith(
      color: context.colors.secondaryContent,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    // Own layer: position ticks several times a second and must not repaint
    // the (often blurred, shadowed) screen around it.
    return RepaintBoundary(
      child: StreamBuilder<Duration>(
        stream: player.position,
        builder: (context, snap) {
          final pos = snap.data ?? Duration.zero;
          final shown = _drag ?? (pos > total ? total : pos);
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ThinSlider.large(
                value: total == Duration.zero ? 0 : pos.inMilliseconds / total.inMilliseconds,
                color: context.colors.onSurface,
                onChanged: (f) => setState(() => _drag = total * f),
                onChangeEnd: (f) {
                  setState(() => _drag = null);
                  unawaited(guarded(context, () => player.seek(total * f)));
                },
              ),
              Row(
                children: [
                  Text(formatDuration(shown), style: labelStyle),
                  const Spacer(),
                  Text('-${formatDuration(total - shown)}', style: labelStyle),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
