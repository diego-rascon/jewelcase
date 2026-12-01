import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:jewelcase/shared/theme/spacing.dart';
import 'package:jewelcase/shared/widgets/feedback/empty_state.dart';
import 'package:jewelcase/shared/widgets/feedback/error_state.dart';
import 'package:material_ui/material_ui.dart';

/// The app's states for a paged list (infinite_scroll_pagination): its
/// loading, error and [empty] states, and a retry button when a later page
/// fails. [retry] is the paging listener's `fetchNextPage`.
PagedChildBuilderDelegate<T> pagedStates<T>({
  required ItemWidgetBuilder<T> itemBuilder,
  required VoidCallback retry,
  required EmptyState empty,
}) => PagedChildBuilderDelegate<T>(
  itemBuilder: itemBuilder,
  firstPageProgressIndicatorBuilder: (_) => const LoadingState(),
  firstPageErrorIndicatorBuilder: (_, error) => ErrorState(error: error, onRetry: retry),
  noItemsFoundIndicatorBuilder: (_) => empty,
  newPageProgressIndicatorBuilder: (_) => const Padding(padding: EdgeInsets.all(Space.xxxl), child: LoadingState()),
  newPageErrorIndicatorBuilder: (_, _) => Padding(
    padding: const EdgeInsets.all(Space.xxxl),
    child: Center(
      child: FilledButton.tonal(onPressed: retry, child: const Text('Couldn’t load more · Retry')),
    ),
  ),
);
