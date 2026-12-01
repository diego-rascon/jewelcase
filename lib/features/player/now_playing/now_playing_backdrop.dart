import 'dart:ui';

import 'package:jewelcase/shared/models/song.dart';
import 'package:jewelcase/shared/theme/motion.dart';
import 'package:jewelcase/shared/theme/palette.dart';
import 'package:jewelcase/shared/widgets/media/cover_art.dart';
import 'package:material_ui/material_ui.dart';

/// The song's artwork, blurred to fill the screen and darkened so white text
/// and controls stay legible, cross-fading between songs.
class NowPlayingBackdrop extends StatelessWidget {
  const NowPlayingBackdrop({super.key, required this.song});

  final Song song;

  static const _blur = 60.0;

  /// The art is blurred beyond recognition, so a small copy does.
  static const _artSize = 150;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      // Its own layer, so the expensive blur is only painted when the art
      // changes. Clamped edges keep the blur from fading to black at the sides.
      RepaintBoundary(
        child: ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: _blur, sigmaY: _blur, tileMode: TileMode.clamp),
          child: AnimatedSwitcher(
            duration: Motion.crossfade,
            layoutBuilder: (current, previous) => Stack(fit: StackFit.expand, children: [...previous, ?current]),
            child: CoverArt(
              key: ValueKey(song.coverArt ?? song.albumId),
              id: song.coverArt,
              seed: song.albumId,
              size: _artSize,
              radius: BorderRadius.zero,
            ),
          ),
        ),
      ),
      // A little darker towards the controls at the bottom.
      const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Palette.artScrimTop, Palette.artScrimBottom],
          ),
        ),
      ),
    ],
  );
}
