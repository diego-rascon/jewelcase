import 'package:jewelcase/features/home/widgets/quick_action.dart';
import 'package:jewelcase/shared/actions/guarded.dart';
import 'package:jewelcase/shared/actions/play_actions.dart';
import 'package:jewelcase/shared/models/album.dart';
import 'package:jewelcase/shared/models/album_sort.dart';
import 'package:jewelcase/shared/navigation/app_route.dart';
import 'package:jewelcase/shared/navigation/nav_controller.dart';
import 'package:jewelcase/shared/services/library_repository.dart';
import 'package:jewelcase/shared/state/session_controller.dart';
import 'package:jewelcase/shared/theme/spacing.dart';
import 'package:jewelcase/shared/widgets/feedback/async_page.dart';
import 'package:jewelcase/shared/widgets/feedback/empty_state.dart';
import 'package:jewelcase/shared/widgets/layout/gutter.dart';
import 'package:jewelcase/shared/widgets/layout/shelf.dart';
import 'package:jewelcase/shared/widgets/media/album_card.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// The home shelves, in order, with their titles.
const _shelves = {
  AlbumSort.recent: 'Recently played',
  AlbumSort.newest: 'Recently added',
  AlbumSort.starred: 'Favorite albums',
  AlbumSort.frequent: 'Most played',
  AlbumSort.random: 'Rediscover',
};

/// A greeting, quick shuffles, and shelves of albums.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const _shelfSize = 20;

  static String _greeting() => switch (DateTime.now().hour) {
    < 5 => 'Good night',
    < 12 => 'Good morning',
    < 18 => 'Good afternoon',
    _ => 'Good evening',
  };

  Future<Map<AlbumSort, List<Album>>> _load(LibraryRepository library) async {
    final lists = await Future.wait([for (final sort in _shelves.keys) library.albums(sort, size: _shelfSize)]);
    return Map.fromIterables(_shelves.keys, lists);
  }

  Future<void> _shuffleFavorites(BuildContext context, LibraryRepository library) =>
      playFrom(context, shuffle: true, () async {
        final songs = await library.favoriteSongs();
        if (songs.isEmpty && context.mounted) {
          toast(context, 'No favorite songs yet — tap the star on a song to add one.');
        }
        return songs;
      });

  @override
  Widget build(BuildContext context) {
    final libraryId = context.select<SessionController, String?>((s) => s.libraryId);
    final library = context.read<LibraryRepository>();
    return AsyncPage<Map<AlbumSort, List<Album>>>(
      title: _greeting(),
      actions: [
        IconButton(
          tooltip: 'Settings',
          onPressed: () => context.open(const SettingsRoute()),
          icon: const Icon(LucideIcons.settings),
        ),
      ],
      deps: [libraryId],
      load: () => _load(library),
      slivers: (context, shelves) => [
        Gutter.box(
          bottom: Space.section,
          child: Wrap(
            spacing: Space.sm,
            runSpacing: Space.sm,
            children: [
              QuickAction(
                icon: LucideIcons.shuffle,
                label: 'Shuffle library',
                onTap: () => playFrom(context, library.randomSongs),
              ),
              QuickAction(
                icon: LucideIcons.star,
                label: 'Shuffle favorites',
                onTap: () => _shuffleFavorites(context, library),
              ),
            ],
          ),
        ),
        if (shelves[AlbumSort.newest]!.isEmpty)
          const EmptyState(
            icon: LucideIcons.libraryBig,
            title: 'Your library is empty',
            message: 'Add music to your Navidrome server and it will show up here.',
          ).sliver
        else
          SliverList.list(
            children: [
              for (final MapEntry(key: sort, value: albums) in shelves.entries)
                if (albums.isNotEmpty)
                  Shelf(
                    title: _shelves[sort]!,
                    itemCount: albums.length,
                    itemBuilder: (context, i) => AlbumCard(album: albums[i]),
                  ),
            ],
          ),
      ],
    );
  }
}
