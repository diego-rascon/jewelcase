import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

/// A [PagingController] over an offset-based API: each page starts where the
/// items so far end, and a page shorter than [pageSize] is the last.
PagingController<int, T> offsetPaging<T>(int pageSize, Future<List<T>> Function(int offset) fetch) =>
    PagingController<int, T>(
      getNextPageKey: (state) => (state.pages.lastOrNull?.length ?? pageSize) < pageSize ? null : state.items.length,
      fetchPage: fetch,
    );
