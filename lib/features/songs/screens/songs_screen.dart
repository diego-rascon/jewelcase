import 'package:jewelcase/shared/models/song.dart';
import 'package:jewelcase/shared/models/song_sort.dart';
import 'package:jewelcase/shared/services/library_repository.dart';
import 'package:jewelcase/shared/utils/paging.dart';
import 'package:jewelcase/shared/utils/song_sorting.dart';
import 'package:jewelcase/shared/widgets/feedback/async_view.dart';
import 'package:jewelcase/shared/widgets/feedback/empty_state.dart';
import 'package:jewelcase/shared/widgets/layout/gutter.dart';
import 'package:jewelcase/shared/widgets/layout/library_scoped.dart';
import 'package:jewelcase/shared/widgets/layout/page_scaffold.dart';
import 'package:jewelcase/shared/widgets/layout/paged_slivers.dart';
import 'package:jewelcase/shared/widgets/songs/song_list_header.dart';
import 'package:jewelcase/shared/widgets/songs/song_tile.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Every song in the library, loaded page by page as you scroll. The server
/// can't sort songs, so a sorted view loads the whole library first and sorts
/// it here.
class SongsScreen extends StatelessWidget {
  const SongsScreen({super.key});

  @override
  Widget build(BuildContext context) => const LibraryScoped(child: _Songs());
}

class _Songs extends StatefulWidget {
  const _Songs();

  @override
  State<_Songs> createState() => _SongsState();
}

class _SongsState extends State<_Songs> {
  static const _pageSize = 100;
  static const _empty = EmptyState(icon: LucideIcons.music, title: 'No songs found');

  late final _library = context.read<LibraryRepository>();
  late final _songs = offsetPaging<Song>(_pageSize, (offset) => _library.songs(size: _pageSize, offset: offset));
  SongSort? _sort;

  @override
  void dispose() {
    _songs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sort = _sort;
    return PageScaffold(
      title: 'Songs',
      slivers: [
        Gutter.box(
          rows: true,
          child: SongListHeader(sort: sort, onSort: (s) => setState(() => _sort = s)),
        ),
        if (sort == null)
          PagedRows<Song>(
            controller: _songs,
            itemBuilder: (context, songs, i) => SongTile(songs: songs, index: i, artistColumn: true),
            empty: _empty,
          )
        else
          AsyncView<List<Song>>(
            frame: AsyncView.sliver,
            load: _library.allSongs,
            builder: (context, all, _) {
              final songs = [for (final (_, s) in sortSongs(all, sort)) s];
              if (songs.isEmpty) return _empty.sliver;
              return Gutter(
                rows: true,
                sliver: SliverList.builder(
                  itemCount: songs.length,
                  itemBuilder: (context, i) => SongTile(songs: songs, index: i, artistColumn: true),
                ),
              );
            },
          ),
      ],
    );
  }
}
