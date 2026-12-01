import 'package:jewelcase/shared/models/album.dart';
import 'package:jewelcase/shared/services/library_repository.dart';
import 'package:jewelcase/shared/utils/paging.dart';
import 'package:jewelcase/shared/widgets/feedback/empty_state.dart';
import 'package:jewelcase/shared/widgets/layout/library_scoped.dart';
import 'package:jewelcase/shared/widgets/layout/page_scaffold.dart';
import 'package:jewelcase/shared/widgets/layout/paged_slivers.dart';
import 'package:jewelcase/shared/widgets/media/album_card.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// The albums tagged [genre] in the selected library, loaded page by page as
/// you scroll.
class GenreScreen extends StatelessWidget {
  const GenreScreen({super.key, required this.genre});

  final String genre;

  @override
  Widget build(BuildContext context) => LibraryScoped(child: _Genre(genre: genre));
}

class _Genre extends StatefulWidget {
  const _Genre({required this.genre});

  final String genre;

  @override
  State<_Genre> createState() => _GenreState();
}

class _GenreState extends State<_Genre> {
  static const _pageSize = 60;

  late final _library = context.read<LibraryRepository>();
  late final _albums = offsetPaging<Album>(
    _pageSize,
    (offset) => _library.albumsByGenre(widget.genre, size: _pageSize, offset: offset),
  );

  @override
  void dispose() {
    _albums.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PageScaffold(
    title: widget.genre,
    slivers: [
      PagedCardGrid<Album>(
        controller: _albums,
        itemBuilder: (context, albums, i) => AlbumCard(album: albums[i]),
        empty: const EmptyState(icon: LucideIcons.disc3, title: 'No albums in this genre'),
      ),
    ],
  );
}
