import 'package:jewelcase/shared/models/album.dart';
import 'package:jewelcase/shared/models/song.dart';
import 'package:jewelcase/shared/navigation/app_route.dart';
import 'package:jewelcase/shared/navigation/nav_controller.dart';
import 'package:jewelcase/shared/theme/theme_context.dart';
import 'package:jewelcase/shared/utils/format.dart';
import 'package:jewelcase/shared/widgets/controls/link_text.dart';
import 'package:material_ui/material_ui.dart';

/// Year, genres, song count and length, with each genre opening its page.
class AlbumMeta extends StatelessWidget {
  const AlbumMeta({super.key, required this.album});

  final Album album;

  @override
  Widget build(BuildContext context) => LinkText(
    [
      if (album.year != null) LinkPart('${album.year}'),
      for (final g in album.genres) LinkPart(g, () => context.open(GenreRoute(g))),
      LinkPart(plural(album.songs.length, 'song')),
      LinkPart(formatLongDuration(totalDuration(album.songs))),
    ],
    separator: dotSeparator,
    maxLines: null,
    // Brighter than the rest of the line, so they read as links on touch
    // screens too.
    linkStyle: TextStyle(color: context.colors.onSurface, decorationColor: context.colors.onSurface),
  );
}
