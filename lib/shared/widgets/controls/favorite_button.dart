import 'package:jewelcase/shared/actions/guarded.dart';
import 'package:jewelcase/shared/models/favorite_kind.dart';
import 'package:jewelcase/shared/state/favorites_controller.dart';
import 'package:jewelcase/shared/theme/motion.dart';
import 'package:jewelcase/shared/theme/theme_context.dart';
import 'package:jewelcase/shared/widgets/icons/filled_icon.dart';
import 'package:jewelcase/shared/widgets/icons/filled_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// The star that favorites a song, album or artist, filled in the theme's
/// `primary` while favorited.
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.id, required this.kind, this.size, this.color});

  final String id;
  final FavoriteKind kind;

  /// `null` takes the ambient [IconButtonTheme]'s size.
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final isFav = context.select<FavoritesController, bool>((f) => f.isFavorite(id));
    return IconButton(
      tooltip: isFav ? 'Remove from favorites' : 'Add to favorites',
      iconSize: size,
      onPressed: () => guarded(context, () => context.read<FavoritesController>().toggle(id, kind)),
      icon: AnimatedSwitcher(
        duration: Motion.medium,
        transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
        child: FilledIcon(
          FilledIcons.star,
          filled: isFav,
          key: ValueKey(isFav),
          color: isFav ? context.colors.primary : color,
        ),
      ),
    );
  }
}
