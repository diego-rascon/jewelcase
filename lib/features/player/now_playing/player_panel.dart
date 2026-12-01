import 'package:jewelcase/features/player/now_playing/now_playing_route.dart';
import 'package:jewelcase/features/player/widgets/seek_bar.dart';
import 'package:jewelcase/features/player/widgets/transport_controls.dart';
import 'package:jewelcase/features/player/widgets/volume_controls.dart';
import 'package:jewelcase/shared/models/favorite_kind.dart';
import 'package:jewelcase/shared/models/song.dart';
import 'package:jewelcase/shared/navigation/app_route.dart';
import 'package:jewelcase/shared/navigation/nav_controller.dart';
import 'package:jewelcase/shared/platform/device.dart';
import 'package:jewelcase/shared/platform/window_layout.dart';
import 'package:jewelcase/shared/theme/icon_sizes.dart';
import 'package:jewelcase/shared/theme/motion.dart';
import 'package:jewelcase/shared/theme/radii.dart';
import 'package:jewelcase/shared/theme/shadows.dart';
import 'package:jewelcase/shared/theme/spacing.dart';
import 'package:jewelcase/shared/theme/theme_context.dart';
import 'package:jewelcase/shared/widgets/controls/favorite_button.dart';
import 'package:jewelcase/shared/widgets/controls/link_text.dart';
import 'package:jewelcase/shared/widgets/media/cover_art.dart';
import 'package:material_ui/material_ui.dart';

/// Now Playing's centered column: the art, the title (with the favorite
/// button), the seek bar, the controls, the volume (where there are no
/// hardware buttons) and [actions].
class PlayerPanel extends StatelessWidget {
  const PlayerPanel({super.key, required this.song, required this.actions});

  /// Roughly how tall everything under the art is, which the art leaves room
  /// for; the volume bar adds [_volumeHeight].
  static const _controlsHeight = 334.0;
  static const _volumeHeight = 68.0;
  static const _minArt = 160.0;
  static const _maxArtPhone = 440.0;
  static const _maxArtWide = 520.0;

  /// The controls never get narrower than this, even under small art.
  static const _minWidth = 360.0;

  final Song song;

  /// The row of buttons under the controls.
  final Widget actions;

  @override
  Widget build(BuildContext context) {
    final showVolume = !Device.hasHardwareVolume;
    final maxArt = context.layout.pick(phone: _maxArtPhone, wide: _maxArtWide);
    return LayoutBuilder(
      builder: (context, c) {
        // Art takes what's left after the controls below it, capped for taste.
        final controls = _controlsHeight + (showVolume ? _volumeHeight : 0);
        final artSize = (c.maxHeight - controls)
            .clamp(_minArt, maxArt)
            .clamp(0.0, c.maxWidth - 2 * Space.xxl)
            .toDouble();
        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: Space.xxl, vertical: Space.sm),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: artSize < _minWidth ? _minWidth : artSize),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Hero(
                    tag: nowPlayingHeroTag,
                    child: AnimatedSwitcher(
                      duration: Motion.medium,
                      child: Container(
                        key: ValueKey(song.coverArt ?? song.id),
                        width: artSize,
                        height: artSize,
                        decoration: const BoxDecoration(borderRadius: Radii.lg, boxShadow: Shadows.lg),
                        child: CoverArt(id: song.coverArt, seed: song.albumId, radius: Radii.lg),
                      ),
                    ),
                  ),
                  const SizedBox(height: Space.xxxl),
                  _Title(song: song),
                  const SizedBox(height: Space.xxl),
                  const SeekBar(),
                  const SizedBox(height: Space.lg),
                  const TransportControls(spread: true),
                  if (showVolume) ...[const SizedBox(height: Space.xl), const VolumeBar()],
                  const SizedBox(height: Space.xxl),
                  actions,
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The title (opening the album) over the artist (opening the artist), and
/// the favorite button, which lines up with repeat below it.
class _Title extends StatelessWidget {
  const _Title({required this.song});

  final Song song;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Space.xxs,
          children: [
            LinkText.single(
              song.title,
              style: context.text.headlineSmall,
              onTap: song.albumId == null ? null : () => context.open(AlbumRoute(song.albumId!)),
            ),
            LinkText.single(
              song.artist ?? '',
              style: context.mutedText.titleMedium?.copyWith(fontWeight: FontWeight.w500),
              onTap: song.artistId == null ? null : () => context.open(ArtistRoute(song.artistId!)),
            ),
          ],
        ),
      ),
      FavoriteButton(id: song.id, kind: FavoriteKind.song, size: IconSizes.large),
    ],
  );
}
