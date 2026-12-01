import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:jewelcase/shared/widgets/feedback/empty_state.dart';
import 'package:jewelcase/shared/widgets/feedback/paged_states.dart';
import 'package:jewelcase/shared/widgets/layout/card_grid.dart';
import 'package:jewelcase/shared/widgets/layout/gutter.dart';
import 'package:material_ui/material_ui.dart';

/// Builds an item of a paged list from every item loaded so far, e.g. to
/// play a song row's list from it.
typedef PagedItemBuilder<T> = Widget Function(BuildContext context, List<T> items, int index);

/// A card grid ([cardGrid]) that loads page by page from [controller] as the
/// user scrolls.
class PagedCardGrid<T> extends StatelessWidget {
  const PagedCardGrid({super.key, required this.controller, required this.itemBuilder, required this.empty});

  final PagingController<int, T> controller;
  final PagedItemBuilder<T> itemBuilder;
  final EmptyState empty;

  @override
  Widget build(BuildContext context) => PagingListener(
    controller: controller,
    builder: (context, state, fetchNextPage) {
      final items = state.items;
      return CardGridLayout(
        builder: (grid) => PagedSliverGrid<int, T>(
          state: state,
          fetchNextPage: fetchNextPage,
          gridDelegate: grid,
          showNewPageProgressIndicatorAsGridChild: false,
          showNewPageErrorIndicatorAsGridChild: false,
          showNoMoreItemsIndicatorAsGridChild: false,
          builderDelegate: pagedStates(
            itemBuilder: (context, _, i) => itemBuilder(context, items, i),
            retry: fetchNextPage,
            empty: empty,
          ),
        ),
      );
    },
  );
}

/// A list of rows (song rows) that loads page by page from [controller] as
/// the user scrolls.
class PagedRows<T> extends StatelessWidget {
  const PagedRows({super.key, required this.controller, required this.itemBuilder, required this.empty});

  final PagingController<int, T> controller;
  final PagedItemBuilder<T> itemBuilder;
  final EmptyState empty;

  @override
  Widget build(BuildContext context) => PagingListener(
    controller: controller,
    builder: (context, state, fetchNextPage) {
      final items = state.items;
      return Gutter(
        rows: true,
        sliver: PagedSliverList<int, T>(
          state: state,
          fetchNextPage: fetchNextPage,
          builderDelegate: pagedStates(
            itemBuilder: (context, _, i) => itemBuilder(context, items, i),
            retry: fetchNextPage,
            empty: empty,
          ),
        ),
      );
    },
  );
}
