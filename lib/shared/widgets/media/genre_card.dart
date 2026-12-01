import 'package:jewelcase/shared/actions/entity_actions.dart';
import 'package:jewelcase/shared/models/genre.dart';
import 'package:jewelcase/shared/navigation/app_route.dart';
import 'package:jewelcase/shared/navigation/nav_controller.dart';
import 'package:jewelcase/shared/theme/radii.dart';
import 'package:jewelcase/shared/utils/format.dart';
import 'package:jewelcase/shared/widgets/media/cover_art.dart';
import 'package:jewelcase/shared/widgets/media/media_card.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// A genre, on a placeholder tile seeded by its name (genres have no art).
class GenreCard extends StatelessWidget {
  const GenreCard({super.key, required this.genre});

  final Genre genre;

  @override
  Widget build(BuildContext context) => MediaCard(
    art: CoverArt(id: null, seed: genre.name, radius: Radii.md, icon: LucideIcons.tag),
    title: genre.name,
    subtitle: plural(genre.albumCount, 'album'),
    onTap: () => context.open(GenreRoute(genre.name)),
    actions: () => [openAction(context, 'Open', LucideIcons.tag, GenreRoute(genre.name))],
  );
}
