import 'package:jewelcase/shared/models/genre.dart';
import 'package:jewelcase/shared/services/library_repository.dart';
import 'package:jewelcase/shared/state/session_controller.dart';
import 'package:jewelcase/shared/utils/library_order.dart';
import 'package:jewelcase/shared/widgets/feedback/async_page.dart';
import 'package:jewelcase/shared/widgets/feedback/empty_state.dart';
import 'package:jewelcase/shared/widgets/layout/card_grid.dart';
import 'package:jewelcase/shared/widgets/media/genre_card.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Every genre in the selected library, as cards that open the genre's
/// albums. The genres are counted from the album list (see [genresOf]), so
/// each card's count matches its page.
class GenresScreen extends StatelessWidget {
  const GenresScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final libraryId = context.select<SessionController, String?>((s) => s.libraryId);
    final library = context.read<LibraryRepository>();
    return AsyncPage<List<Genre>>(
      title: 'Genres',
      deps: [libraryId],
      load: () async => genresOf(await library.allAlbums()),
      onRefresh: library.refresh,
      slivers: (context, genres) => [
        if (genres.isEmpty)
          const EmptyState(icon: LucideIcons.tags, title: 'No genres found').sliver
        else
          CardGridSliver(
            itemCount: genres.length,
            itemBuilder: (context, i) => GenreCard(genre: genres[i]),
          ),
      ],
    );
  }
}
