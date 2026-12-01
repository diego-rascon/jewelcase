import 'package:jewelcase/shared/actions/entity_actions.dart';
import 'package:jewelcase/shared/models/artist.dart';
import 'package:jewelcase/shared/navigation/app_route.dart';
import 'package:jewelcase/shared/navigation/nav_controller.dart';
import 'package:jewelcase/shared/utils/format.dart';
import 'package:jewelcase/shared/widgets/media/cover_art.dart';
import 'package:jewelcase/shared/widgets/media/media_card.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

class ArtistCard extends StatelessWidget {
  const ArtistCard({super.key, required this.artist});

  final Artist artist;

  @override
  Widget build(BuildContext context) => MediaCard(
    art: CoverArt(id: artist.coverArt, seed: artist.id, circle: true, icon: LucideIcons.user),
    title: artist.name,
    subtitle: artist.albumCount > 0 ? plural(artist.albumCount, 'album') : null,
    round: true,
    onTap: () => context.open(ArtistRoute(artist.id)),
    actions: () => artistActions(context, artist),
  );
}
