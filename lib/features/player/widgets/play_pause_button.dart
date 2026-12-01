import 'package:jewelcase/shared/actions/guarded.dart';
import 'package:jewelcase/shared/state/player_controller.dart';
import 'package:jewelcase/shared/theme/icon_sizes.dart';
import 'package:jewelcase/shared/theme/motion.dart';
import 'package:jewelcase/shared/widgets/icons/filled_icon.dart';
import 'package:jewelcase/shared/widgets/icons/filled_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Play/pause, with a spinner while the song buffers.
class PlayPauseButton extends StatelessWidget {
  const PlayPauseButton({super.key, this.iconSize});

  /// `null` takes the ambient [IconButtonTheme]'s size.
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final p = context.read<PlayerController>();
    final (playing, buffering, hasQueue) = context.select<PlayerController, (bool, bool, bool)>(
      (p) => (p.playing, p.buffering, p.hasQueue),
    );
    return IconButton(
      tooltip: playing ? 'Pause' : 'Play',
      iconSize: iconSize,
      onPressed: hasQueue ? () => guarded(context, p.togglePlay) : null,
      icon: buffering && playing
          ? const _Spinner()
          : AnimatedSwitcher(
              duration: Motion.fast,
              child: FilledIcon(playing ? FilledIcons.pause : FilledIcons.play, key: ValueKey(playing)),
            ),
    );
  }
}

/// Sized like the icon it replaces, which [IconButton] passes down.
class _Spinner extends StatelessWidget {
  const _Spinner();

  static const _inset = 0.2;
  static const _stroke = 2.0;

  @override
  Widget build(BuildContext context) {
    final s = IconTheme.of(context).size ?? IconSizes.large;
    return SizedBox.square(
      dimension: s,
      child: Padding(
        padding: EdgeInsets.all(s * _inset),
        child: CircularProgressIndicator(strokeWidth: _stroke, color: IconTheme.of(context).color),
      ),
    );
  }
}
