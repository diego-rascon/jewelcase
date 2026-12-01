import 'package:jewelcase/shared/models/playlist.dart';
import 'package:jewelcase/shared/navigation/app_route.dart';
import 'package:jewelcase/shared/navigation/destination.dart';
import 'package:jewelcase/shared/navigation/nav_controller.dart';
import 'package:jewelcase/shared/services/library_repository.dart';
import 'package:jewelcase/shared/state/playlists_controller.dart';
import 'package:jewelcase/shared/utils/library_order.dart';
import 'package:jewelcase/shared/widgets/feedback/async_view.dart';
import 'package:jewelcase/shared/widgets/layout/shelf.dart';
import 'package:jewelcase/shared/widgets/media/playlist_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Favorite songs, then the playlists, last edited first: the server doesn't
/// record when a playlist was played. Loads on its own so playlist edits
/// don't reload the whole overview.
class PlaylistShelf extends StatelessWidget {
  const PlaylistShelf({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final library = context.read<LibraryRepository>();
    final revision = context.select<PlaylistsController, int>((p) => p.revision);
    return AsyncView<List<Playlist>>(
      deps: [revision],
      // Too small a space for the loading and error states.
      frame: (_) => const SizedBox.shrink(),
      load: () async => newestFirst(await library.playlists(), (p) => p.changed).take(count - 1).toList(),
      builder: (context, lists, _) => Shelf(
        title: 'Playlists',
        onOpen: () => context.open(const SectionRoute(Destination.playlists)),
        itemCount: lists.length + 1,
        itemBuilder: (context, i) => i == 0 ? const FavoriteSongsCard() : PlaylistCard(playlist: lists[i - 1]),
      ),
    );
  }
}
