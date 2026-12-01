import 'package:jewelcase/shared/models/song.dart';
import 'package:jewelcase/shared/theme/color_tokens.dart';
import 'package:jewelcase/shared/theme/icon_sizes.dart';
import 'package:jewelcase/shared/theme/palette.dart';
import 'package:jewelcase/shared/theme/radii.dart';
import 'package:jewelcase/shared/theme/sizes.dart';
import 'package:jewelcase/shared/theme/theme_context.dart';
import 'package:jewelcase/shared/widgets/icons/filled_icon.dart';
import 'package:jewelcase/shared/widgets/icons/filled_icons.dart';
import 'package:jewelcase/shared/widgets/media/cover_art.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// A song's cover at the start of a list row. Marks the current song, and
/// shows a play icon while the row is [hovered], as a hint that a click plays it.
class SongCover extends StatelessWidget {
  const SongCover({super.key, required this.song, this.current = false, this.hovered = false});

  final Song song;
  final bool current;
  final bool hovered;

  @override
  Widget build(BuildContext context) {
    final icon = current
        ? Icon(LucideIcons.audioLines, size: IconSizes.medium, color: context.colors.primary)
        : hovered
        ? const FilledIcon(FilledIcons.play, size: IconSizes.medium, color: Palette.white)
        : null;
    return SizedBox(
      width: Sizes.rowArt,
      child: Stack(
        children: [
          CoverArt(id: song.coverArt, seed: song.albumId),
          if (icon != null)
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Palette.black.withValues(alpha: Opacities.scrim),
                  borderRadius: Radii.sm,
                ),
                child: icon,
              ),
            ),
        ],
      ),
    );
  }
}
