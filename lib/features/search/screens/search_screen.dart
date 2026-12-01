import 'dart:async';

import 'package:jewelcase/features/search/widgets/search_field.dart';
import 'package:jewelcase/features/search/widgets/search_results.dart';
import 'package:jewelcase/shared/models/search_results.dart';
import 'package:jewelcase/shared/navigation/destination.dart';
import 'package:jewelcase/shared/navigation/nav_controller.dart';
import 'package:jewelcase/shared/services/library_repository.dart';
import 'package:jewelcase/shared/state/session_controller.dart';
import 'package:jewelcase/shared/widgets/feedback/async_view.dart';
import 'package:jewelcase/shared/widgets/feedback/empty_state.dart';
import 'package:jewelcase/shared/widgets/layout/page_scaffold.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  /// How long typing pauses before the search runs.
  static const _debounce = Duration(milliseconds: 300);

  final _controller = TextEditingController();
  final _focus = FocusNode();
  Timer? _timer;
  String _query = '';

  late final NavController _nav;
  late int _seenSelections;

  @override
  void initState() {
    super.initState();
    _nav = context.read<NavController>();
    _seenSelections = _nav.selections;
    _nav.addListener(_onNav);
  }

  /// Focuses the field whenever Search is picked from the sidebar or tabs.
  /// (The first pick builds this screen, and `autofocus` covers it.)
  void _onNav() {
    if (_nav.selections == _seenSelections) return;
    _seenSelections = _nav.selections;
    if (_nav.current != Destination.search) return;
    // After the frame that brings the section onstage, and only if this screen
    // is on top: picking Search pops any page opened from it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && (ModalRoute.isCurrentOf(context) ?? false)) _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _nav.removeListener(_onNav);
    _timer?.cancel();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _timer?.cancel();
    _timer = Timer(_debounce, () {
      final q = value.trim();
      if (q != _query) setState(() => _query = q);
    });
  }

  @override
  Widget build(BuildContext context) {
    final libraryId = context.select<SessionController, String?>((s) => s.libraryId);
    final library = context.read<LibraryRepository>();
    final query = _query;
    return PageScaffold(
      title: 'Search',
      header: SearchField(controller: _controller, focusNode: _focus, onChanged: _onChanged),
      slivers: [
        if (query.isEmpty)
          const EmptyState(
            icon: LucideIcons.textSearch,
            title: 'Find something to play',
            message: 'Search for artists, albums and songs in your library.',
          ).sliver
        else
          AsyncView<SearchResults>(
            // The current search runs again when the user switches library.
            deps: [query, libraryId],
            frame: AsyncView.sliver,
            load: () => library.search(query),
            builder: (context, results, _) => results.isEmpty
                ? EmptyState(icon: LucideIcons.searchX, title: 'No results for “$query”').sliver
                : SearchResultsView(results: results),
          ),
      ],
    );
  }
}
