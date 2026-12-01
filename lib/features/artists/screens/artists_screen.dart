import 'package:jewelcase/features/artists/widgets/artist_row.dart';
import 'package:jewelcase/shared/models/artist.dart';
import 'package:jewelcase/shared/services/library_repository.dart';
import 'package:jewelcase/shared/state/favorites_controller.dart';
import 'package:jewelcase/shared/state/session_controller.dart';
import 'package:jewelcase/shared/widgets/controls/favorites_filter_chip.dart';
import 'package:jewelcase/shared/widgets/feedback/async_view.dart';
import 'package:jewelcase/shared/widgets/feedback/empty_state.dart';
import 'package:jewelcase/shared/widgets/layout/gutter.dart';
import 'package:jewelcase/shared/widgets/layout/page_scaffold.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Alphabetical artist list with a favorites filter.
class ArtistsScreen extends StatefulWidget {
  const ArtistsScreen({super.key});

  @override
  State<ArtistsScreen> createState() => _ArtistsScreenState();
}

class _ArtistsScreenState extends State<ArtistsScreen> {
  final _scroll = ScrollController();
  bool _favoritesOnly = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _setFavoritesOnly(bool value) {
    setState(() => _favoritesOnly = value);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final libraryId = context.select<SessionController, String?>((s) => s.libraryId);
    final library = context.read<LibraryRepository>();
    return PageScaffold(
      title: 'Artists',
      controller: _scroll,
      header: FavoritesFilterChip(selected: _favoritesOnly, onSelected: _setFavoritesOnly),
      slivers: [
        AsyncView<List<Artist>>(
          deps: [libraryId],
          frame: AsyncView.sliver,
          load: library.artists,
          builder: (context, artists, _) => _ArtistList(artists: artists, favoritesOnly: _favoritesOnly),
        ),
      ],
    );
  }
}

class _ArtistList extends StatelessWidget {
  const _ArtistList({required this.artists, required this.favoritesOnly});

  final List<Artist> artists;
  final bool favoritesOnly;

  @override
  Widget build(BuildContext context) {
    // Only the filtered view depends on what is starred.
    final favorites = favoritesOnly ? context.watch<FavoritesController>() : null;
    final visible = favorites == null ? artists : artists.where((a) => favorites.isFavorite(a.id)).toList();
    if (visible.isEmpty) {
      return (favoritesOnly
              ? const EmptyState(
                  icon: LucideIcons.star,
                  title: 'No favorite artists',
                  message: 'Use “Add to favorites” on any artist to see them here.',
                )
              : const EmptyState(icon: LucideIcons.user, title: 'No artists found'))
          .sliver;
    }
    return Gutter(
      rows: true,
      sliver: SliverFixedExtentList.builder(
        itemExtent: ArtistRow.height,
        itemCount: visible.length,
        itemBuilder: (context, i) => ArtistRow(artist: visible[i]),
      ),
    );
  }
}
