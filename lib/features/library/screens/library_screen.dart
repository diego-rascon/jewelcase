import 'package:jewelcase/features/library/services/library_overview.dart';
import 'package:jewelcase/features/library/widgets/genre_tile.dart';
import 'package:jewelcase/features/library/widgets/playlist_shelf.dart';
import 'package:jewelcase/shared/navigation/app_route.dart';
import 'package:jewelcase/shared/navigation/destination.dart';
import 'package:jewelcase/shared/navigation/nav_controller.dart';
import 'package:jewelcase/shared/platform/window_layout.dart';
import 'package:jewelcase/shared/services/library_repository.dart';
import 'package:jewelcase/shared/state/session_controller.dart';
import 'package:jewelcase/shared/theme/spacing.dart';
import 'package:jewelcase/shared/widgets/feedback/async_page.dart';
import 'package:jewelcase/shared/widgets/feedback/empty_state.dart';
import 'package:jewelcase/shared/widgets/layout/shelf.dart';
import 'package:jewelcase/shared/widgets/media/album_card.dart';
import 'package:jewelcase/shared/widgets/media/artist_card.dart';
import 'package:jewelcase/shared/widgets/songs/song_tile.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Phone-only: a shelf each of albums, playlists, artists, songs and genres,
/// most recently played first. Each heading opens the full list.
class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  static const _genreTileWidth = 180.0;
  static const _genresPerColumn = 2;

  /// How much narrower than the screen a column of songs is, so the next one
  /// peeks in.
  static const _songColumnPeek = 30.0;

  @override
  Widget build(BuildContext context) {
    final libraryId = context.select<SessionController, String?>((s) => s.libraryId);
    final library = context.read<LibraryRepository>();
    final layout = context.layout;
    void openAll(Destination d) => context.open(SectionRoute(d));

    return AsyncPage<LibraryOverview>(
      title: 'Library',
      deps: [libraryId],
      load: () => loadLibraryOverview(library),
      onRefresh: library.refresh,
      slivers: (context, data) {
        final LibraryOverview(:albums, :artists, :songs, :genres) = data;
        if (albums.isEmpty) {
          return [
            const EmptyState(
              icon: LucideIcons.libraryBig,
              title: 'Your library is empty',
              message: 'Add music to your Navidrome server and it will show up here.',
            ).sliver,
          ];
        }
        return [
          SliverList.list(
            children: [
              Shelf(
                title: 'Albums',
                onOpen: () => openAll(Destination.albums),
                itemCount: albums.length,
                itemBuilder: (context, i) => AlbumCard(album: albums[i]),
              ),
              const PlaylistShelf(count: overviewCards),
              if (artists.isNotEmpty)
                Shelf(
                  title: 'Artists',
                  onOpen: () => openAll(Destination.artists),
                  itemCount: artists.length,
                  itemBuilder: (context, i) => ArtistCard(artist: artists[i]),
                ),
              // Columns of song rows.
              if (songs.isNotEmpty)
                Shelf(
                  title: 'Songs',
                  onOpen: () => openAll(Destination.songs),
                  itemWidth: layout.width - layout.gutter - _songColumnPeek,
                  height: null,
                  spacing: 0,
                  rows: true,
                  itemCount: (songs.length / overviewSongRows).ceil(),
                  itemBuilder: (context, c) => Column(
                    children: [
                      for (var i = c * overviewSongRows; i < (c + 1) * overviewSongRows && i < songs.length; i++)
                        SongTile(songs: songs, index: i),
                    ],
                  ),
                ),
              // Genre tiles, two to a column.
              if (genres.isNotEmpty)
                Shelf(
                  title: 'Genres',
                  onOpen: () => openAll(Destination.genres),
                  itemWidth: _genreTileWidth,
                  height: null,
                  spacing: Space.sm,
                  itemCount: (genres.length / _genresPerColumn).ceil(),
                  itemBuilder: (context, c) => Column(
                    spacing: Space.sm,
                    children: [
                      for (final g in genres.skip(c * _genresPerColumn).take(_genresPerColumn)) GenreTile(genre: g),
                    ],
                  ),
                ),
            ],
          ),
        ];
      },
    );
  }
}
