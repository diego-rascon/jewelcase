import 'package:jewelcase/shared/actions/queue_actions.dart';
import 'package:jewelcase/shared/menus/menu_action.dart';
import 'package:jewelcase/shared/menus/more_button.dart';
import 'package:jewelcase/shared/models/song.dart';
import 'package:jewelcase/shared/models/song_sort.dart';
import 'package:jewelcase/shared/platform/window_layout.dart';
import 'package:jewelcase/shared/state/player_controller.dart';
import 'package:jewelcase/shared/utils/format.dart';
import 'package:jewelcase/shared/utils/song_sorting.dart';
import 'package:jewelcase/shared/widgets/detail/detail_page.dart';
import 'package:jewelcase/shared/widgets/feedback/empty_state.dart';
import 'package:jewelcase/shared/widgets/layout/gutter.dart';
import 'package:jewelcase/shared/widgets/songs/song_list_header.dart';
import 'package:jewelcase/shared/widgets/songs/song_tile.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// A playlist's page (a real one, or Favorite songs): its header, then its
/// songs under column headings that sort them. Play and the menu use the
/// sorted order. Phones show no headings, so they keep the list's order.
class SongListPage extends StatefulWidget {
  const SongListPage({
    super.key,
    required this.songs,
    required this.cover,
    this.tintCoverId,
    required this.title,
    this.subtitle,
    this.details = const [],
    this.actions = const [],
    this.menuActions = const [],
    this.rowActions,
    required this.empty,
  });

  final List<Song> songs;
  final Widget cover;
  final String? tintCoverId;
  final String title;
  final Widget? subtitle;

  /// Shown before the song count and length in the details line.
  final List<String?> details;
  final List<Widget> actions;

  /// After the queue actions in the page's menu.
  final List<MenuAction> menuActions;

  /// Extra actions for the row of the song at [position] in [songs].
  final List<MenuAction> Function(int position)? rowActions;
  final EmptyState empty;

  @override
  State<SongListPage> createState() => _SongListPageState();
}

class _SongListPageState extends State<SongListPage> {
  SongSort? _sort;

  @override
  Widget build(BuildContext context) {
    final player = context.read<PlayerController>();
    final wide = context.layout.wide;
    // Each song keeps its position in the list: playlists edit by position.
    final rows = sortSongs(widget.songs, wide ? _sort : null);
    final songs = [for (final (_, s) in rows) s];

    return DetailPage(
      cover: widget.cover,
      tintCoverId: widget.tintCoverId,
      title: widget.title,
      subtitle: widget.subtitle,
      meta: Text(joinDot([...widget.details, plural(songs.length, 'song'), formatLongDuration(totalDuration(songs))])),
      onPlay: songs.isEmpty ? null : (shuffle) => player.playSongs(songs, shuffle: shuffle),
      actions: widget.actions,
      menu: MoreButton(actions: () => [...queueActions(context, () async => songs), ...widget.menuActions]),
      slivers: [
        if (songs.isEmpty)
          SliverToBoxAdapter(child: widget.empty)
        else ...[
          if (wide)
            Gutter.box(
              rows: true,
              child: SongListHeader(sort: _sort, onSort: (s) => setState(() => _sort = s)),
            ),
          // Built lazily: lists can run into the thousands.
          Gutter(
            rows: true,
            sliver: SliverList.builder(
              itemCount: songs.length,
              itemBuilder: (context, i) => SongTile(
                songs: songs,
                index: i,
                artistColumn: true,
                extraActions: widget.rowActions?.call(rows[i].$1) ?? const [],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
