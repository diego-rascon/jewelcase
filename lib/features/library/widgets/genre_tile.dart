import 'package:jewelcase/shared/models/genre.dart';
import 'package:jewelcase/shared/navigation/app_route.dart';
import 'package:jewelcase/shared/navigation/nav_controller.dart';
import 'package:jewelcase/shared/theme/radii.dart';
import 'package:jewelcase/shared/theme/spacing.dart';
import 'package:jewelcase/shared/theme/theme_context.dart';
import 'package:jewelcase/shared/utils/format.dart';
import 'package:material_ui/material_ui.dart';

/// A compact genre button: its name and album count.
class GenreTile extends StatelessWidget {
  const GenreTile({super.key, required this.genre});

  final Genre genre;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.surfaceContainerHigh,
    borderRadius: Radii.md,
    child: InkWell(
      borderRadius: Radii.md,
      onTap: () => context.open(GenreRoute(genre.name)),
      child: Padding(
        padding: const EdgeInsets.all(Space.md),
        child: Row(
          spacing: Space.sm,
          children: [
            Expanded(
              child: Text(genre.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.titleSmall),
            ),
            Text(plural(genre.albumCount, 'album'), style: context.mutedText.bodySmall),
          ],
        ),
      ),
    ),
  );
}
