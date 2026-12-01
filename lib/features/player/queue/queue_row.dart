import 'package:jewelcase/shared/models/song.dart';
import 'package:jewelcase/shared/theme/spacing.dart';
import 'package:jewelcase/shared/theme/theme_context.dart';
import 'package:jewelcase/shared/utils/format.dart';
import 'package:jewelcase/shared/widgets/controls/hoverable.dart';
import 'package:jewelcase/shared/widgets/songs/song_cover.dart';
import 'package:material_ui/material_ui.dart';

/// A song in the queue: cover, title and artist, then [trailing] (or the
/// duration).
class QueueRow extends StatelessWidget {
  const QueueRow({super.key, required this.song, this.onTap, this.trailing, this.current = false});

  /// Keeps the rounded hover shape off the panel's edges. With the tile's own
  /// padding, covers line up with the headings.
  static const inset = Space.sm;

  final Song song;
  final VoidCallback? onTap;
  final Widget? trailing;

  /// The song playing now, set in bold.
  final bool current;

  @override
  Widget build(BuildContext context) {
    final muted = context.mutedText.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: inset),
      child: Material(
        type: MaterialType.transparency,
        child: Hoverable(
          builder: (context, hovered, _) => ListTile(
            onTap: onTap,
            contentPadding: const EdgeInsets.only(left: Space.lg - inset),
            leading: SongCover(song: song, hovered: hovered && onTap != null),
            title: Text(
              song.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.bodyLarge?.copyWith(fontWeight: current ? FontWeight.w700 : FontWeight.w500),
            ),
            subtitle: Text(song.artist ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: muted),
            trailing:
                trailing ??
                // The up-next buttons carry their own padding; a bare duration
                // needs the same to line up with them.
                Padding(
                  padding: const EdgeInsets.only(right: Space.sm),
                  child: Text(formatDuration(song.duration), style: muted),
                ),
          ),
        ),
      ),
    );
  }
}
