import 'package:jewelcase/shared/actions/guarded.dart';
import 'package:jewelcase/shared/actions/queue_actions.dart';
import 'package:jewelcase/shared/menus/menu_action.dart';
import 'package:jewelcase/shared/models/album.dart';
import 'package:jewelcase/shared/models/artist.dart';
import 'package:jewelcase/shared/models/favorite_kind.dart';
import 'package:jewelcase/shared/models/song.dart';
import 'package:jewelcase/shared/navigation/app_route.dart';
import 'package:jewelcase/shared/navigation/nav_controller.dart';
import 'package:jewelcase/shared/services/library_repository.dart';
import 'package:jewelcase/shared/state/favorites_controller.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

// The context menus of songs, albums and artists.

MenuAction favoriteAction(BuildContext context, String id, FavoriteKind kind) {
  final favs = context.read<FavoritesController>();
  final isFav = favs.isFavorite(id);
  return MenuAction(
    isFav ? 'Remove from favorites' : 'Add to favorites',
    isFav ? LucideIcons.starOff : LucideIcons.star,
    () => guarded(context, () => favs.toggle(id, kind)),
  );
}

MenuAction openAction(BuildContext context, String label, IconData icon, AppRoute route) =>
    MenuAction(label, icon, () => context.open(route));

List<MenuAction> songActions(BuildContext context, Song song, {List<MenuAction> extra = const []}) => [
  ...queueActions(context, () async => [song]),
  favoriteAction(context, song.id, FavoriteKind.song),
  if (song.albumId case final id?) openAction(context, 'Go to album', LucideIcons.disc3, AlbumRoute(id)),
  if (song.artistId case final id?) openAction(context, 'Go to artist', LucideIcons.user, ArtistRoute(id)),
  ...extra,
];

/// [includePlay] adds Play and Shuffle, for places that don't already have
/// those as buttons.
List<MenuAction> albumActions(BuildContext context, Album album, {bool includePlay = true}) {
  final library = context.read<LibraryRepository>();
  return [
    ...queueActions(context, () => library.albumSongs(album), includePlay: includePlay),
    favoriteAction(context, album.id, FavoriteKind.album),
    if (album.artistId case final id?) openAction(context, 'Go to artist', LucideIcons.user, ArtistRoute(id)),
  ];
}

List<MenuAction> artistActions(BuildContext context, Artist artist) => [
  openAction(context, 'Open', LucideIcons.user, ArtistRoute(artist.id)),
  favoriteAction(context, artist.id, FavoriteKind.artist),
];
