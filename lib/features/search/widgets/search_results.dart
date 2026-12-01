import 'package:jewelcase/shared/models/search_results.dart';
import 'package:jewelcase/shared/theme/spacing.dart';
import 'package:jewelcase/shared/widgets/layout/gutter.dart';
import 'package:jewelcase/shared/widgets/layout/section_header.dart';
import 'package:jewelcase/shared/widgets/layout/shelf.dart';
import 'package:jewelcase/shared/widgets/media/album_card.dart';
import 'package:jewelcase/shared/widgets/media/artist_card.dart';
import 'package:jewelcase/shared/widgets/songs/song_tile.dart';
import 'package:material_ui/material_ui.dart';

/// Search results as slivers: the top songs, then shelves of artists and
/// albums.
class SearchResultsView extends StatelessWidget {
  const SearchResultsView({super.key, required this.results});

  static const _songsShown = 8;

  final SearchResults results;

  @override
  Widget build(BuildContext context) {
    final SearchResults(:songs, :artists, :albums) = results;
    return SliverMainAxisGroup(
      slivers: [
        if (songs.isNotEmpty) ...[
          Gutter.box(child: const SectionHeader('Songs')),
          Gutter(
            rows: true,
            bottom: Space.section,
            sliver: SliverList.builder(
              itemCount: songs.length.clamp(0, _songsShown),
              itemBuilder: (context, i) => SongTile(songs: songs, index: i),
            ),
          ),
        ],
        SliverList.list(
          children: [
            if (artists.isNotEmpty)
              Shelf(
                title: 'Artists',
                height: Shelf.artistCardHeight,
                itemWidth: Shelf.artistCardWidth,
                itemCount: artists.length,
                itemBuilder: (context, i) => ArtistCard(artist: artists[i]),
              ),
            if (albums.isNotEmpty)
              Shelf(
                title: 'Albums',
                itemCount: albums.length,
                itemBuilder: (context, i) => AlbumCard(album: albums[i]),
              ),
          ],
        ),
      ],
    );
  }
}
