import 'package:jewelcase/features/player/now_playing/now_playing_route.dart';
import 'package:jewelcase/features/player/widgets/floating_card.dart';
import 'package:jewelcase/features/player/widgets/queue_button.dart';
import 'package:jewelcase/features/player/widgets/track_panel.dart';
import 'package:jewelcase/features/player/widgets/transport_controls.dart';
import 'package:jewelcase/features/player/widgets/volume_controls.dart';
import 'package:jewelcase/shared/actions/entity_actions.dart';
import 'package:jewelcase/shared/menus/more_button.dart';
import 'package:jewelcase/shared/models/favorite_kind.dart';
import 'package:jewelcase/shared/models/song.dart';
import 'package:jewelcase/shared/state/player_controller.dart';
import 'package:jewelcase/shared/theme/icon_sizes.dart';
import 'package:jewelcase/shared/theme/motion.dart';
import 'package:jewelcase/shared/theme/spacing.dart';
import 'package:jewelcase/shared/widgets/controls/favorite_button.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Desktop: a floating, frosted bar over the bottom of the content area:
/// transport · track panel · queue and volume. Placed by `PlayerBarHost`.
class PlayerBar extends StatelessWidget {
  const PlayerBar({super.key});

  static const height = 64.0;
  static const margin = Space.lg;

  /// Wide enough for every control plus the track panel at its full width;
  /// past this the bar stays centered instead of stretching.
  static const maxWidth = 1200.0;
  static const _trackPanelWidth = 560.0;

  // Shuffle/repeat and the volume slider only show from these bar widths;
  // the track panel takes what's left.
  static const _modesWidth = 640.0;
  static const _volumeSliderWidth = 960.0;
  static const _volumeSlider = 100.0;

  @override
  Widget build(BuildContext context) {
    final song = context.select<PlayerController, Song?>((p) => p.current);
    return AnimatedSwitcher(
      duration: Motion.medium,
      switchInCurve: Motion.enter,
      switchOutCurve: Motion.exit,
      transitionBuilder: (child, anim) => FadeTransition(
        opacity: anim,
        child: SlideTransition(
          position: Tween(begin: const Offset(0, 0.4), end: Offset.zero).animate(anim),
          child: child,
        ),
      ),
      child: song == null
          ? const SizedBox(width: double.infinity)
          : FloatingCard(
              key: const ValueKey('bar'),
              height: height,
              padding: const EdgeInsets.symmetric(horizontal: Space.md),
              child: IconButtonTheme(
                data: smallIconButtons,
                child: LayoutBuilder(builder: (context, constraints) => _row(context, song, constraints.maxWidth)),
              ),
            ),
    );
  }

  Widget _row(BuildContext context, Song song, double width) => Row(
    spacing: Space.sm,
    children: [
      TransportControls(uniform: true, showModes: width >= _modesWidth),
      Expanded(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _trackPanelWidth),
            child: TrackPanel(
              song: song,
              padding: const EdgeInsets.symmetric(vertical: Space.sm),
              links: true,
              trailing: [
                FavoriteButton(id: song.id, kind: FavoriteKind.song),
                MoreButton(actions: () => songActions(context, song)),
              ],
            ),
          ),
        ),
      ),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const QueueButton(),
          VolumeControl(width: width >= _volumeSliderWidth ? _volumeSlider : null),
          IconButton(
            tooltip: 'Now playing',
            onPressed: () => openNowPlaying(context),
            icon: const Icon(LucideIcons.maximize2),
          ),
        ],
      ),
    ],
  );
}
