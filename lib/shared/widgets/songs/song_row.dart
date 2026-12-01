import 'package:jewelcase/shared/platform/window_layout.dart';
import 'package:jewelcase/shared/theme/sizes.dart';
import 'package:jewelcase/shared/theme/spacing.dart';
import 'package:material_ui/material_ui.dart';

/// The column layout shared by `SongTile` and `SongListHeader`, so the header
/// lines up with the rows. The artist, album and duration columns only show
/// in the wide layout.
class SongRow extends StatelessWidget {
  const SongRow({
    super.key,
    required this.leading,
    required this.title,
    this.artist,
    required this.album,
    required this.favorite,
    required this.duration,
    required this.more,
  });

  /// The width of the track-number column, for rows without covers.
  static const numberWidth = Sizes.compactButton;

  static const _durationWidth = 52.0;

  final Widget leading;
  final Widget title;
  final Widget? artist;
  final Widget? album;
  final Widget favorite;
  final Widget duration;
  final Widget more;

  @override
  Widget build(BuildContext context) {
    final wide = context.layout.wide;
    final artistColumn = wide && artist != null;
    return Row(
      children: [
        leading,
        const SizedBox(width: Space.md),
        Expanded(flex: artistColumn ? 4 : 5, child: title),
        if (artistColumn) ...[const SizedBox(width: Space.lg), Expanded(flex: 3, child: artist!)],
        if (wide && album != null) ...[const SizedBox(width: Space.lg), Expanded(flex: 3, child: album!)],
        favorite,
        if (wide) ...[SizedBox(width: _durationWidth, child: duration), const SizedBox(width: Space.md)],
        more,
      ],
    );
  }
}
