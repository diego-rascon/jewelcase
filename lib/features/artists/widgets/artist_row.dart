import 'package:jewelcase/shared/actions/entity_actions.dart';
import 'package:jewelcase/shared/menus/context_menu_region.dart';
import 'package:jewelcase/shared/models/artist.dart';
import 'package:jewelcase/shared/navigation/app_route.dart';
import 'package:jewelcase/shared/navigation/nav_controller.dart';
import 'package:jewelcase/shared/theme/sizes.dart';
import 'package:jewelcase/shared/theme/theme_context.dart';
import 'package:jewelcase/shared/utils/format.dart';
import 'package:jewelcase/shared/widgets/media/cover_art.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// An artist in the Artists list: round art, name and album count.
class ArtistRow extends StatelessWidget {
  const ArtistRow({super.key, required this.artist});

  static const height = 68.0;

  final Artist artist;

  @override
  Widget build(BuildContext context) => ContextMenuRegion(
    actions: () => artistActions(context, artist),
    child: ListTile(
      onTap: () => context.open(ArtistRoute(artist.id)),
      leading: SizedBox(
        width: Sizes.avatar,
        child: CoverArt(id: artist.coverArt, seed: artist.id, circle: true, icon: LucideIcons.user),
      ),
      title: Text(artist.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.titleMedium),
      subtitle: artist.albumCount > 0 ? Text(plural(artist.albumCount, 'album')) : null,
      trailing: const Icon(LucideIcons.chevronRight),
    ),
  );
}
