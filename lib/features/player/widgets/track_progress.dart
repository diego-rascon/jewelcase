import 'package:jewelcase/shared/actions/guarded.dart';
import 'package:jewelcase/shared/state/player_controller.dart';
import 'package:jewelcase/shared/theme/spacing.dart';
import 'package:jewelcase/shared/widgets/controls/thin_slider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// The song's progress as a [ThinSlider] under the track's text. When
/// [seekable], a click or horizontal drag seeks.
class TrackProgress extends StatelessWidget {
  const TrackProgress({super.key, required this.seekable});

  final bool seekable;

  @override
  Widget build(BuildContext context) {
    final p = context.read<PlayerController>();
    final bar = RepaintBoundary(
      child: StreamBuilder<Duration>(
        stream: p.position,
        builder: (context, snap) {
          final total = p.duration;
          return ThinSlider(
            value: total == Duration.zero ? 0 : (snap.data ?? Duration.zero).inMilliseconds / total.inMilliseconds,
            onChangeEnd: seekable ? (f) => guarded(context, () => p.seek(total * f)) : null,
          );
        },
      ),
    );
    // Phones: a fixed gap above the line. Desktop: the slider's taller hit
    // area leaves room around it.
    return seekable
        ? bar
        : Padding(
            padding: const EdgeInsets.only(top: Space.xs),
            child: bar,
          );
  }
}
