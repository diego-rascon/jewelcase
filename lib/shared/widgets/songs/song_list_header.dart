import 'package:jewelcase/shared/models/song_sort.dart';
import 'package:jewelcase/shared/platform/window_layout.dart';
import 'package:jewelcase/shared/theme/icon_sizes.dart';
import 'package:jewelcase/shared/theme/sizes.dart';
import 'package:jewelcase/shared/theme/spacing.dart';
import 'package:jewelcase/shared/widgets/songs/song_row.dart';
import 'package:jewelcase/shared/widgets/songs/sort_button.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Column headings for a list of `SongTile`s. Tapping a column sorts by it:
/// ascending, then descending, then back to the list's own order.
class SongListHeader extends StatelessWidget {
  const SongListHeader({super.key, required this.sort, required this.onSort, this.showCover = true});

  final SongSort? sort;
  final ValueChanged<SongSort?> onSort;

  /// Match the `SongTile`s below.
  final bool showCover;

  @override
  Widget build(BuildContext context) {
    Widget column(String label, SongSortField field, {IconData? icon, bool end = false}) =>
        SortButton(label: label, icon: icon, field: field, sort: sort, onSort: onSort, end: end);
    // Invisible stand-ins that take the same space as the rows' buttons.
    Widget placeholder(IconData icon) => Visibility.maintain(
      visible: false,
      child: IconButton(iconSize: IconSizes.small, onPressed: null, icon: Icon(icon)),
    );
    Widget start(Widget child) => Align(alignment: Alignment.centerLeft, child: child);

    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.rowInset, Space.xs, Space.rowInset, Space.xxs),
      child: SongRow(
        leading: SizedBox(width: showCover ? Sizes.rowArt : SongRow.numberWidth),
        // Narrow rows stack the artist under the title, so both headings share one cell.
        title: context.layout.wide
            ? start(column('Title', SongSortField.title))
            : Row(
                spacing: Space.xl,
                children: [column('Title', SongSortField.title), column('Artist', SongSortField.artist)],
              ),
        artist: start(column('Artist', SongSortField.artist)),
        album: start(column('Album', SongSortField.album)),
        favorite: placeholder(LucideIcons.star),
        duration: Align(
          alignment: Alignment.centerRight,
          child: column('Duration', SongSortField.duration, icon: LucideIcons.clock, end: true),
        ),
        more: placeholder(LucideIcons.ellipsis),
      ),
    );
  }
}
