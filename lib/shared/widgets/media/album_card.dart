import 'package:jewelcase/shared/actions/entity_actions.dart';
import 'package:jewelcase/shared/actions/play_actions.dart';
import 'package:jewelcase/shared/models/album.dart';
import 'package:jewelcase/shared/navigation/app_route.dart';
import 'package:jewelcase/shared/navigation/nav_controller.dart';
import 'package:jewelcase/shared/services/library_repository.dart';
import 'package:jewelcase/shared/theme/radii.dart';
import 'package:jewelcase/shared/widgets/media/cover_art.dart';
import 'package:jewelcase/shared/widgets/media/media_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class AlbumCard extends StatelessWidget {
  const AlbumCard({super.key, required this.album, this.showYear = false});

  final Album album;

  /// The year as the subtitle instead of the artist (an artist's albums).
  final bool showYear;

  @override
  Widget build(BuildContext context) => MediaCard(
    art: CoverArt(id: album.coverArt, seed: album.id, radius: Radii.md),
    title: album.name,
    subtitle: showYear ? (album.year?.toString() ?? '') : album.artist,
    onTap: () => context.open(AlbumRoute(album.id)),
    onPlay: () => playFrom(context, () => context.read<LibraryRepository>().albumSongs(album)),
    actions: () => albumActions(context, album),
  );
}
