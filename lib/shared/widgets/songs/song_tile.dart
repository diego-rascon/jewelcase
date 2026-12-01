import 'package:jewelcase/shared/actions/entity_actions.dart';
import 'package:jewelcase/shared/actions/play_actions.dart';
import 'package:jewelcase/shared/menus/context_menu_region.dart';
import 'package:jewelcase/shared/menus/menu_action.dart';
import 'package:jewelcase/shared/menus/more_button.dart';
import 'package:jewelcase/shared/models/favorite_kind.dart';
import 'package:jewelcase/shared/models/song.dart';
import 'package:jewelcase/shared/platform/device.dart';
import 'package:jewelcase/shared/platform/window_layout.dart';
import 'package:jewelcase/shared/state/favorites_controller.dart';
import 'package:jewelcase/shared/state/player_controller.dart';
import 'package:jewelcase/shared/theme/color_tokens.dart';
import 'package:jewelcase/shared/theme/icon_sizes.dart';
import 'package:jewelcase/shared/theme/radii.dart';
import 'package:jewelcase/shared/theme/spacing.dart';
import 'package:jewelcase/shared/theme/theme_context.dart';
import 'package:jewelcase/shared/utils/format.dart';
import 'package:jewelcase/shared/widgets/controls/favorite_button.dart';
import 'package:jewelcase/shared/widgets/controls/hoverable.dart';
import 'package:jewelcase/shared/widgets/icons/filled_icon.dart';
import 'package:jewelcase/shared/widgets/icons/filled_icons.dart';
import 'package:jewelcase/shared/widgets/songs/song_cover.dart';
import 'package:jewelcase/shared/widgets/songs/song_row.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// One row of a song list: the song at [index] of [songs], which a tap plays
/// from there. Shows the cover (or track number), title, artist and favorite
/// button, and in the wide layout the album and duration columns.
///
/// Rows draw a hairline below themselves. A hovered row's fill reaches over
/// the hairline above it and hides its own, so the separators touching it
/// disappear without the rows knowing about each other.
class SongTile extends StatelessWidget {
  const SongTile({
    super.key,
    required this.songs,
    required this.index,
    this.showCover = true,
    this.showAlbum = true,
    this.showArtist = true,
    this.artistColumn = false,
    this.extraActions = const [],
  });

  final List<Song> songs;
  final int index;
  final bool showCover;
  final bool showAlbum;
  final bool showArtist;

  /// In the wide layout, show the artist in its own column instead of under
  /// the title. Set it on lists with a `SongListHeader`, so the row matches
  /// the header's columns.
  final bool artistColumn;
  final List<MenuAction> extraActions;

  Song get song => songs[index];

  @override
  Widget build(BuildContext context) {
    List<MenuAction> actions() => songActions(context, song, extra: extraActions);
    return ContextMenuRegion(
      actions: actions,
      child: Hoverable(
        builder: (context, hovered, _) => Stack(
          clipBehavior: Clip.none,
          children: [
            if (hovered)
              Positioned(
                left: 0,
                right: 0,
                top: -1,
                bottom: 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: context.colors.hoverFillOpaque, borderRadius: Radii.md),
                ),
              ),
            Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: Radii.md,
                onTap: () => playList(context, songs, index),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Space.rowInset),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: hovered ? Colors.transparent : context.colors.separator),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: Space.sm),
                      child: _content(context, hovered, actions),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _content(BuildContext context, bool hovered, List<MenuAction> Function() actions) {
    final scheme = context.colors;
    final muted = context.mutedText.bodyMedium;
    final isCurrent = context.select<PlayerController, bool>((p) => p.current?.id == song.id);
    final isFav = context.select<FavoritesController, bool>((f) => f.isFavorite(song.id));
    final artistColumn = context.layout.wide && this.artistColumn;
    final artist = showArtist ? song.artist : null;
    Text line(String? text) => Text(text ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: muted);

    return SongRow(
      leading: showCover
          ? SongCover(song: song, current: isCurrent, hovered: hovered)
          : SizedBox(
              width: SongRow.numberWidth,
              child: Center(
                child: isCurrent
                    ? Icon(LucideIcons.audioLines, color: scheme.primary, size: IconSizes.medium)
                    : hovered
                    ? const FilledIcon(FilledIcons.play, size: IconSizes.medium)
                    : Text('${song.track ?? ''}', style: muted),
              ),
            ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            song.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodyLarge?.copyWith(
              fontWeight: FontWeight.w500,
              color: isCurrent ? scheme.primary : null,
            ),
          ),
          if (!artistColumn && artist != null) line(artist),
        ],
      ),
      artist: artistColumn ? line(artist) : null,
      album: showAlbum ? line(song.album) : null,
      // Without hover (touch screens) it always shows.
      favorite: Opacity(
        opacity: !Device.hasHover || hovered || isFav ? 1 : 0,
        child: FavoriteButton(id: song.id, kind: FavoriteKind.song, size: IconSizes.small),
      ),
      duration: Text(formatDuration(song.duration), style: muted, textAlign: TextAlign.right),
      more: MoreButton(actions: actions, size: IconSizes.small),
    );
  }
}
