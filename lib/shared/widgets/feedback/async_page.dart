import 'package:jewelcase/shared/widgets/feedback/async_view.dart';
import 'package:jewelcase/shared/widgets/layout/page_scaffold.dart';
import 'package:material_ui/material_ui.dart';

/// A [PageScaffold] whose content is loaded once ([AsyncView]): the title
/// stays up while it loads or fails, and pulling down reloads it.
class AsyncPage<T> extends StatelessWidget {
  const AsyncPage({
    super.key,
    required this.title,
    this.actions = const [],
    this.deps = const [],
    required this.load,
    required this.slivers,
    this.onRefresh,
  });

  final String title;
  final List<Widget> actions;
  final List<Object?> deps;
  final Future<T> Function() load;
  final List<Widget> Function(BuildContext context, T data) slivers;

  /// Runs before a pull-to-refresh reload, e.g. to drop a cache.
  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) => AsyncView<T>(
    deps: deps,
    load: load,
    frame: (state) => PageScaffold(title: title, actions: actions, slivers: [AsyncView.sliver(state)]),
    builder: (context, data, reload) => PageScaffold(
      title: title,
      actions: actions,
      onRefresh: () {
        onRefresh?.call();
        return reload();
      },
      slivers: slivers(context, data),
    ),
  );
}
