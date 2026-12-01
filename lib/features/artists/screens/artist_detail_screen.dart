import 'package:jewelcase/features/artists/widgets/artist_bio.dart';
import 'package:jewelcase/shared/models/album.dart';
import 'package:jewelcase/shared/models/artist.dart';
import 'package:jewelcase/shared/models/artist_info.dart';
import 'package:jewelcase/shared/models/favorite_kind.dart';
import 'package:jewelcase/shared/models/song.dart';
import 'package:jewelcase/shared/services/library_repository.dart';
import 'package:jewelcase/shared/state/player_controller.dart';
import 'package:jewelcase/shared/theme/spacing.dart';
import 'package:jewelcase/shared/utils/compare.dart';
import 'package:jewelcase/shared/utils/format.dart';
import 'package:jewelcase/shared/widgets/controls/favorite_button.dart';
import 'package:jewelcase/shared/widgets/detail/detail_page.dart';
import 'package:jewelcase/shared/widgets/feedback/async_view.dart';
import 'package:jewelcase/shared/widgets/layout/card_grid.dart';
import 'package:jewelcase/shared/widgets/layout/gutter.dart';
import 'package:jewelcase/shared/widgets/layout/section_header.dart';
import 'package:jewelcase/shared/widgets/layout/shelf.dart';
import 'package:jewelcase/shared/widgets/media/album_card.dart';
import 'package:jewelcase/shared/widgets/media/artist_card.dart';
import 'package:jewelcase/shared/widgets/media/cover_art.dart';
import 'package:jewelcase/shared/widgets/songs/song_tile.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

typedef _ArtistData = ({Artist artist, ArtistInfo info, List<Song> topSongs});

class ArtistDetailScreen extends StatelessWidget {
  const ArtistDetailScreen({super.key, required this.artistId});

  final String artistId;

  Future<_ArtistData> _load(LibraryRepository library) async {
    final artist = await library.artist(artistId);
    // Info and top songs come from Last.fm via Navidrome; tolerate failures.
    final (info, top) = await (
      library.artistInfo(artistId).catchError((_) => const ArtistInfo()),
      library.topSongs(artist.name).catchError((_) => <Song>[]),
    ).wait;
    return (artist: artist, info: info, topSongs: top);
  }

  @override
  Widget build(BuildContext context) {
    final library = context.read<LibraryRepository>();
    return AsyncView<_ArtistData>(
      frame: AsyncView.page,
      load: () => _load(library),
      builder: (context, d, _) => _ArtistPage(data: d),
    );
  }
}

class _ArtistPage extends StatefulWidget {
  const _ArtistPage({required this.data});

  final _ArtistData data;

  @override
  State<_ArtistPage> createState() => _ArtistPageState();
}

class _ArtistPageState extends State<_ArtistPage> {
  static const _topSongsShown = 5;

  bool _showAllTop = false;
  bool _fetchingSongs = false;

  /// Plays every song by the artist; Play is disabled while the albums are
  /// fetched.
  Future<void> _playAll(List<Album> albums, bool shuffle) async {
    final library = context.read<LibraryRepository>();
    final player = context.read<PlayerController>();
    setState(() => _fetchingSongs = true);
    try {
      await player.playSongs(await library.songsOfAlbums(albums), shuffle: shuffle);
    } finally {
      if (mounted) setState(() => _fetchingSongs = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final (:artist, :info, :topSongs) = widget.data;
    final player = context.read<PlayerController>();
    final albums = stableSorted(artist.albums, (a, b) => (b.year ?? 0).compareTo(a.year ?? 0));
    final shownTop = _showAllTop ? topSongs.length : topSongs.length.clamp(0, _topSongsShown);

    // Play starts with the top songs; with shuffle on, it mixes the whole
    // discography.
    Future<void> play(bool shuffle) => topSongs.isNotEmpty && (!shuffle || albums.isEmpty)
        ? player.playSongs(topSongs, shuffle: shuffle)
        : _playAll(albums, shuffle);

    return DetailPage(
      cover: CoverArt(id: artist.coverArt, seed: artist.id, circle: true, icon: LucideIcons.user),
      kicker: 'Artist',
      title: artist.name,
      meta: Text(joinDot([plural(albums.length, 'album'), if (topSongs.isNotEmpty) 'Top songs available'])),
      onPlay: _fetchingSongs || (topSongs.isEmpty && albums.isEmpty) ? null : play,
      actions: [FavoriteButton(id: artist.id, kind: FavoriteKind.artist)],
      slivers: [
        if (info.biography != null)
          Gutter.box(
            bottom: Space.section,
            child: ArtistBio(text: info.biography!),
          ),
        if (topSongs.isNotEmpty) ...[
          Gutter.box(
            child: SectionHeader(
              'Popular',
              trailing: topSongs.length > _topSongsShown
                  ? TextButton(
                      onPressed: () => setState(() => _showAllTop = !_showAllTop),
                      child: Text(_showAllTop ? 'Show less' : 'Show all'),
                    )
                  : null,
            ),
          ),
          Gutter(
            rows: true,
            bottom: Space.section,
            sliver: SliverList.builder(
              itemCount: shownTop,
              itemBuilder: (context, i) => SongTile(songs: topSongs, index: i, showArtist: false),
            ),
          ),
        ],
        Gutter.box(child: const SectionHeader('Discography')),
        CardGridSliver(
          itemCount: albums.length,
          itemBuilder: (context, i) => AlbumCard(album: albums[i], showYear: true),
        ),
        if (info.similar.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.only(top: Space.section),
            sliver: SliverToBoxAdapter(
              child: Shelf(
                title: 'Fans also like',
                height: Shelf.artistCardHeight,
                itemWidth: Shelf.artistCardWidth,
                itemCount: info.similar.length,
                itemBuilder: (context, i) => ArtistCard(artist: info.similar[i]),
              ),
            ),
          ),
      ],
    );
  }
}
