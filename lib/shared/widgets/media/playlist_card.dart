import 'package:jewelcase/shared/actions/entity_actions.dart';
import 'package:jewelcase/shared/actions/play_actions.dart';
import 'package:jewelcase/shared/models/playlist.dart';
import 'package:jewelcase/shared/navigation/app_route.dart';
import 'package:jewelcase/shared/navigation/nav_controller.dart';
import 'package:jewelcase/shared/services/library_repository.dart';
import 'package:jewelcase/shared/utils/format.dart';
import 'package:jewelcase/shared/widgets/media/media_card.dart';
import 'package:jewelcase/shared/widgets/media/playlist_cover.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class PlaylistCard extends StatelessWidget {
  const PlaylistCard({super.key, required this.playlist});

  final Playlist playlist;

  @override
  Widget build(BuildContext context) {
    final route = PlaylistRoute(playlist);
    return MediaCard(
      art: PlaylistCover(playlist: playlist),
      title: playlist.name,
      subtitle: plural(playlist.songCount, 'song'),
      onTap: () => context.open(route),
      onPlay: () => playFrom(context, () => context.read<LibraryRepository>().playlistSongs(playlist.id)),
      actions: () => [openAction(context, 'Open', LucideIcons.listMusic, route)],
    );
  }
}

/// The automatic Favorite songs playlist, listed before the real ones.
class FavoriteSongsCard extends StatelessWidget {
  const FavoriteSongsCard({super.key});

  @override
  Widget build(BuildContext context) => MediaCard(
    art: const FavoriteSongsCover(),
    title: FavoriteSongsCover.title,
    subtitle: 'Automatic playlist',
    onTap: () => context.open(const FavoriteSongsRoute()),
    onPlay: () => playFrom(context, context.read<LibraryRepository>().favoriteSongs),
    actions: () => [openAction(context, 'Open', LucideIcons.star, const FavoriteSongsRoute())],
  );
}
