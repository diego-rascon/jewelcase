import 'package:jewelcase/shared/models/playlist.dart';
import 'package:jewelcase/shared/theme/radii.dart';
import 'package:jewelcase/shared/widgets/media/cover_art.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// A playlist's cover, with the playlist icon on its placeholder.
class PlaylistCover extends StatelessWidget {
  const PlaylistCover({super.key, required this.playlist, this.radius = Radii.md});

  final Playlist playlist;
  final BorderRadius radius;

  @override
  Widget build(BuildContext context) =>
      CoverArt(id: playlist.coverArt, seed: playlist.id, radius: radius, icon: LucideIcons.listMusic);
}

/// The automatic Favorite songs playlist's placeholder cover, the same on
/// its card, sidebar entry and page.
class FavoriteSongsCover extends StatelessWidget {
  const FavoriteSongsCover({super.key, this.radius = Radii.md});

  static const title = 'Favorite songs';

  final BorderRadius radius;

  @override
  Widget build(BuildContext context) => CoverArt(id: null, seed: 'favorites', radius: radius, icon: LucideIcons.star);
}
