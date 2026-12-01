import 'package:jewelcase/features/player/widgets/play_pause_button.dart';
import 'package:jewelcase/shared/actions/guarded.dart';
import 'package:jewelcase/shared/state/player_controller.dart';
import 'package:jewelcase/shared/theme/color_tokens.dart';
import 'package:jewelcase/shared/theme/icon_sizes.dart';
import 'package:jewelcase/shared/theme/spacing.dart';
import 'package:jewelcase/shared/theme/theme_context.dart';
import 'package:jewelcase/shared/widgets/controls/mode_icon.dart';
import 'package:jewelcase/shared/widgets/icons/filled_icon.dart';
import 'package:jewelcase/shared/widgets/icons/filled_icons.dart';
import 'package:just_audio/just_audio.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Shuffle · previous · play/pause · next · repeat.
class TransportControls extends StatelessWidget {
  const TransportControls({super.key, this.uniform = false, this.showModes = true, this.spread = false});

  /// Every button the same size, the ambient [IconButtonTheme]'s, side by
  /// side with no extra gaps (the player bars). Otherwise they're Now
  /// Playing's: previous, play/pause and next at [IconSizes.xlarge] with gaps
  /// between them, shuffle and repeat at [IconSizes.large].
  final bool uniform;
  final bool showModes;

  /// Fill the available width, with shuffle and repeat pushed to the edges.
  final bool spread;

  @override
  Widget build(BuildContext context) {
    final p = context.read<PlayerController>();
    final (shuffle, loopMode, hasQueue) = context.select<PlayerController, (bool, LoopMode, bool)>(
      (p) => (p.shuffle, p.loopMode, p.hasQueue),
    );
    final scheme = context.colors;
    // Shuffle and repeat take the theme's primary while on: white in the
    // app's neutral theme, the art's color in Now Playing.
    final active = scheme.primary;
    final transportSize = uniform ? null : IconSizes.xlarge;
    final modeSize = uniform ? null : IconSizes.large;

    final skipButtons = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: uniform ? 0 : Space.xl,
      children: [
        IconButton(
          tooltip: 'Previous',
          iconSize: transportSize,
          color: scheme.onSurface,
          onPressed: hasQueue ? () => guarded(context, p.previous) : null,
          icon: const FilledIcon(FilledIcons.skipBack),
        ),
        IconTheme.merge(
          data: IconThemeData(color: scheme.onSurface),
          child: PlayPauseButton(iconSize: transportSize),
        ),
        IconButton(
          tooltip: 'Next',
          iconSize: transportSize,
          color: scheme.onSurface,
          onPressed: hasQueue ? () => guarded(context, p.next) : null,
          icon: const FilledIcon(FilledIcons.skipForward),
        ),
      ],
    );
    if (!showModes) return skipButtons;

    final shuffleButton = IconButton(
      tooltip: 'Shuffle',
      iconSize: modeSize,
      color: shuffle ? active : scheme.secondaryContent,
      onPressed: () => guarded(context, p.toggleShuffle),
      icon: ModeIcon(icon: LucideIcons.shuffle, on: shuffle, color: active),
    );
    final repeatButton = IconButton(
      tooltip: switch (loopMode) {
        LoopMode.off => 'Repeat',
        LoopMode.all => 'Repeat all',
        LoopMode.one => 'Repeat one',
      },
      iconSize: modeSize,
      color: loopMode == LoopMode.off ? scheme.secondaryContent : active,
      onPressed: () => guarded(context, p.cycleLoopMode),
      icon: ModeIcon(
        icon: loopMode == LoopMode.one ? LucideIcons.repeat1 : LucideIcons.repeat,
        on: loopMode != LoopMode.off,
        color: active,
      ),
    );
    return Row(
      mainAxisSize: spread ? MainAxisSize.max : MainAxisSize.min,
      children: [shuffleButton, if (spread) const Spacer(), skipButtons, if (spread) const Spacer(), repeatButton],
    );
  }
}
