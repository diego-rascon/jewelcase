import 'package:jewelcase/features/albums/widgets/album_meta.dart';
import 'package:jewelcase/features/albums/widgets/disc_heading.dart';
import 'package:jewelcase/shared/actions/entity_actions.dart';
import 'package:jewelcase/shared/menus/more_button.dart';
import 'package:jewelcase/shared/models/album.dart';
import 'package:jewelcase/shared/models/favorite_kind.dart';
import 'package:jewelcase/shared/navigation/app_route.dart';
import 'package:jewelcase/shared/navigation/nav_controller.dart';
import 'package:jewelcase/shared/services/library_repository.dart';
import 'package:jewelcase/shared/state/player_controller.dart';
import 'package:jewelcase/shared/theme/radii.dart';
import 'package:jewelcase/shared/theme/theme_context.dart';
import 'package:jewelcase/shared/widgets/controls/download_button.dart';
import 'package:jewelcase/shared/widgets/controls/favorite_button.dart';
import 'package:jewelcase/shared/widgets/controls/link_text.dart';
import 'package:jewelcase/shared/widgets/detail/detail_page.dart';
import 'package:jewelcase/shared/widgets/feedback/async_view.dart';
import 'package:jewelcase/shared/widgets/layout/gutter.dart';
import 'package:jewelcase/shared/widgets/media/cover_art.dart';
import 'package:jewelcase/shared/widgets/songs/song_tile.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class AlbumDetailScreen extends StatelessWidget {
  const AlbumDetailScreen({super.key, required this.albumId});

  final String albumId;

  @override
  Widget build(BuildContext context) {
    final library = context.read<LibraryRepository>();
    return AsyncView<Album>(
      frame: AsyncView.page,
      load: () => library.album(albumId),
      builder: (context, album, _) => _AlbumPage(album: album),
    );
  }
}

class _AlbumPage extends StatelessWidget {
  const _AlbumPage({required this.album});

  final Album album;

  @override
  Widget build(BuildContext context) {
    final player = context.read<PlayerController>();
    final songs = album.songs;
    final multiDisc = songs.map((s) => s.discNumber ?? 1).toSet().length > 1;
    return DetailPage(
      cover: CoverArt(id: album.coverArt, seed: album.id, radius: Radii.md),
      tintCoverId: album.coverArt,
      title: album.name,
      subtitle: album.artist == null
          ? null
          : LinkText.single(
              album.artist!,
              style: context.text.titleMedium?.copyWith(color: context.colors.primary),
              onTap: album.artistId == null ? null : () => context.open(ArtistRoute(album.artistId!)),
            ),
      meta: AlbumMeta(album: album),
      onPlay: songs.isEmpty ? null : (shuffle) => player.playSongs(songs, shuffle: shuffle),
      actions: [
        FavoriteButton(id: album.id, kind: FavoriteKind.album),
        const DownloadButton(),
      ],
      menu: MoreButton(actions: () => albumActions(context, album, includePlay: false)),
      slivers: [
        Gutter(
          rows: true,
          sliver: SliverList.list(
            children: [
              for (final (i, s) in songs.indexed) ...[
                if (multiDisc && (i == 0 || s.discNumber != songs[i - 1].discNumber))
                  DiscHeading(disc: s.discNumber ?? 1),
                SongTile(
                  songs: songs,
                  index: i,
                  showCover: false,
                  showAlbum: false,
                  showArtist: s.artist != album.artist,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
