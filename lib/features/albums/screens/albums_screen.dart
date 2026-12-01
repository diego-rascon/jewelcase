import 'dart:async';

import 'package:collection/collection.dart';
import 'package:jewelcase/features/albums/widgets/album_sort_chip.dart';
import 'package:jewelcase/shared/models/album.dart';
import 'package:jewelcase/shared/models/album_sort.dart';
import 'package:jewelcase/shared/services/library_repository.dart';
import 'package:jewelcase/shared/services/preferences.dart';
import 'package:jewelcase/shared/state/favorites_controller.dart';
import 'package:jewelcase/shared/theme/spacing.dart';
import 'package:jewelcase/shared/utils/album_sorting.dart';
import 'package:jewelcase/shared/utils/paging.dart';
import 'package:jewelcase/shared/widgets/controls/favorites_filter_chip.dart';
import 'package:jewelcase/shared/widgets/feedback/async_view.dart';
import 'package:jewelcase/shared/widgets/feedback/empty_state.dart';
import 'package:jewelcase/shared/widgets/layout/card_grid.dart';
import 'package:jewelcase/shared/widgets/layout/library_scoped.dart';
import 'package:jewelcase/shared/widgets/layout/page_scaffold.dart';
import 'package:jewelcase/shared/widgets/layout/paged_slivers.dart';
import 'package:jewelcase/shared/widgets/media/album_card.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// All albums, sortable, loaded page by page as you scroll. The favorites
/// filter loads every starred album at once and sorts them locally, since
/// the server can't sort starred albums.
class AlbumsScreen extends StatelessWidget {
  const AlbumsScreen({super.key});

  @override
  Widget build(BuildContext context) => const LibraryScoped(child: _Albums());
}

class _Albums extends StatefulWidget {
  const _Albums();

  @override
  State<_Albums> createState() => _AlbumsState();
}

class _AlbumsState extends State<_Albums> {
  static const _pageSize = 60;

  late final _prefs = context.read<Preferences>();
  late final _library = context.read<LibraryRepository>();

  /// The last sort the user picked.
  late AlbumSort _sort =
      AlbumSortChip.sorts.firstWhereOrNull((s) => s.apiValue == _prefs.albumSort) ?? AlbumSort.alphabeticalByArtist;
  bool _favoritesOnly = false;

  late final _albums = offsetPaging<Album>(
    _pageSize,
    (offset) => _library.albums(_sort, size: _pageSize, offset: offset),
  );

  void _setSort(AlbumSort sort) {
    unawaited(_prefs.setAlbumSort(sort.apiValue).catchError((Object e) => debugPrint('Could not save: $e')));
    setState(() => _sort = sort);
    _albums.refresh();
  }

  void _setFavoritesOnly(bool value) => setState(() => _favoritesOnly = value);

  @override
  void dispose() {
    _albums.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PageScaffold(
    title: 'Albums',
    header: Wrap(
      spacing: Space.sm,
      runSpacing: Space.sm,
      children: [
        AlbumSortChip(sort: _sort, onChanged: _setSort),
        FavoritesFilterChip(selected: _favoritesOnly, onSelected: _setFavoritesOnly),
      ],
    ),
    slivers: [
      if (_favoritesOnly)
        _FavoriteAlbums(sort: _sort)
      else
        PagedCardGrid<Album>(
          controller: _albums,
          itemBuilder: (context, albums, i) => AlbumCard(album: albums[i]),
          empty: const EmptyState(icon: LucideIcons.disc3, title: 'No albums found'),
        ),
    ],
  );
}

/// Every starred album at once, sorted here: the server can't sort them.
class _FavoriteAlbums extends StatelessWidget {
  const _FavoriteAlbums({required this.sort});

  final AlbumSort sort;

  @override
  Widget build(BuildContext context) {
    final library = context.read<LibraryRepository>();
    return AsyncView<List<Album>>(
      frame: AsyncView.sliver,
      load: () async => (await library.starred()).albums,
      builder: (context, starred, _) {
        // Hide albums unstarred since the list was loaded.
        final favorites = context.watch<FavoritesController>();
        final albums = sortAlbums([...starred.where((a) => favorites.isFavorite(a.id))], sort);
        if (albums.isEmpty) {
          return const EmptyState(
            icon: LucideIcons.star,
            title: 'No favorite albums',
            message: 'Use “Add to favorites” on any album to see it here.',
          ).sliver;
        }
        return CardGridSliver(
          itemCount: albums.length,
          itemBuilder: (context, i) => AlbumCard(album: albums[i]),
        );
      },
    );
  }
}
