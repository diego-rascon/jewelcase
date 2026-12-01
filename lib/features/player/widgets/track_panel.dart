import 'package:jewelcase/features/player/now_playing/now_playing_route.dart';
import 'package:jewelcase/features/player/widgets/track_progress.dart';
import 'package:jewelcase/shared/models/song.dart';
import 'package:jewelcase/shared/navigation/app_route.dart';
import 'package:jewelcase/shared/navigation/nav_controller.dart';
import 'package:jewelcase/shared/theme/sizes.dart';
import 'package:jewelcase/shared/theme/spacing.dart';
import 'package:jewelcase/shared/theme/theme_context.dart';
import 'package:jewelcase/shared/widgets/controls/link_text.dart';
import 'package:jewelcase/shared/widgets/media/cover_art.dart';
import 'package:material_ui/material_ui.dart';

/// Cover, title, "artist — album" and a thin progress line for the current
/// song, then [trailing]. Shared by the player bar and the mini player.
///
/// With [links] (the player bar) the cover opens Now Playing, the title and
/// album link to the album, the artist links to the artist, and the progress
/// line can be clicked or dragged to seek. In the mini player the whole card
/// is the tap target, so none of that applies.
class TrackPanel extends StatelessWidget {
  const TrackPanel({
    super.key,
    required this.song,
    required this.padding,
    this.links = false,
    this.trailing = const [],
  });

  final Song song;
  final EdgeInsets padding;
  final bool links;
  final List<Widget> trailing;

  @override
  Widget build(BuildContext context) {
    VoidCallback? open(AppRoute? route) => links && route != null ? () => context.open(route) : null;
    final album = song.albumId == null ? null : AlbumRoute(song.albumId!);
    final artist = song.artistId == null ? null : ArtistRoute(song.artistId!);

    Widget art = SizedBox(
      width: Sizes.rowArt,
      child: CoverArt(id: song.coverArt, seed: song.albumId),
    );
    // On phones Now Playing grows out of the whole mini player instead, with
    // the art riding along.
    if (links) {
      art = MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () => openNowPlaying(context),
          child: Hero(tag: nowPlayingHeroTag, child: art),
        ),
      );
    }

    return Padding(
      padding: padding,
      child: Row(
        spacing: Space.md,
        children: [
          art,
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LinkText.single(song.title, style: context.text.titleSmall, onTap: open(album)),
                LinkText(
                  [
                    if (song.artist case final name?) LinkPart(name, open(artist)),
                    if (song.album case final name?) LinkPart(name, open(album)),
                  ],
                  separator: ' — ',
                  style: context.mutedText.bodySmall,
                ),
                TrackProgress(seekable: links),
              ],
            ),
          ),
          if (trailing.isNotEmpty) Row(mainAxisSize: MainAxisSize.min, children: trailing),
        ],
      ),
    );
  }
}
