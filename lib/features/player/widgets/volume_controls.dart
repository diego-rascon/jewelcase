import 'package:jewelcase/shared/actions/guarded.dart';
import 'package:jewelcase/shared/state/player_controller.dart';
import 'package:jewelcase/shared/theme/icon_sizes.dart';
import 'package:jewelcase/shared/theme/sizes.dart';
import 'package:jewelcase/shared/theme/theme_context.dart';
import 'package:jewelcase/shared/widgets/controls/thin_slider.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Mutes, or unmutes to full volume. Its icon shows the volume.
class MuteButton extends StatelessWidget {
  const MuteButton({super.key, this.iconSize});

  /// `null` takes the ambient [IconButtonTheme]'s size.
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final p = context.read<PlayerController>();
    final v = context.select<PlayerController, double>((p) => p.volume);
    return IconButton(
      tooltip: v == 0 ? 'Unmute' : 'Mute',
      iconSize: iconSize,
      onPressed: () => guarded(context, p.toggleMute),
      icon: Icon(
        v == 0
            ? LucideIcons.volumeX
            : v < 0.5
            ? LucideIcons.volume1
            : LucideIcons.volume2,
      ),
    );
  }
}

/// The player bar's volume: the mute button, then a slider [width] wide
/// (`null` shows only the button).
class VolumeControl extends StatelessWidget {
  const VolumeControl({super.key, this.width});

  final double? width;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const MuteButton(),
      if (width != null) SizedBox(width: width, child: const _VolumeSlider()),
    ],
  );
}

/// Now Playing's volume: a full-width slider between the mute button and a
/// loudspeaker icon.
class VolumeBar extends StatelessWidget {
  const VolumeBar({super.key});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const MuteButton(iconSize: IconSizes.large),
      const Expanded(child: _VolumeSlider(large: true)),
      // As wide as the mute button, so the slider sits centered.
      SizedBox(
        width: Sizes.button,
        child: Icon(LucideIcons.volume2, size: IconSizes.large, color: context.colors.onSurfaceVariant),
      ),
    ],
  );
}

class _VolumeSlider extends StatelessWidget {
  const _VolumeSlider({this.large = false});

  final bool large;

  @override
  Widget build(BuildContext context) {
    final p = context.read<PlayerController>();
    final v = context.select<PlayerController, double>((p) => p.volume);
    void set(double v) => guarded(context, () => p.setVolume(v));
    return large
        ? ThinSlider.large(value: v, color: context.colors.onSurface, onChanged: set, onChangeEnd: set)
        : ThinSlider(value: v, onChanged: set, onChangeEnd: set);
  }
}
