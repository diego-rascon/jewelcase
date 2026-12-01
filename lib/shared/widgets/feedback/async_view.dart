import 'package:flutter/foundation.dart';
import 'package:jewelcase/shared/widgets/feedback/error_state.dart';
import 'package:material_ui/material_ui.dart';

/// Loads data with [load] and re-runs it whenever [deps] change (e.g. the
/// selected library). Renders loading and error states consistently.
class AsyncView<T> extends StatefulWidget {
  const AsyncView({super.key, required this.load, required this.builder, this.deps = const [], this.frame});

  final Future<T> Function() load;
  final Widget Function(BuildContext context, T data, Future<void> Function() reload) builder;
  final List<Object?> deps;

  /// Wraps the loading and error states, e.g. to give them an app bar.
  final Widget Function(Widget child)? frame;

  /// For pushed detail pages: loading/error states get a back button.
  static Widget page(Widget child) => Scaffold(backgroundColor: Colors.transparent, appBar: AppBar(), body: child);

  /// For an [AsyncView] among a scroll view's slivers: the states fill the
  /// rest of it. Its builder then returns a sliver.
  static Widget sliver(Widget child) => SliverFillRemaining(hasScrollBody: false, child: child);

  @override
  State<AsyncView<T>> createState() => _AsyncViewState<T>();
}

class _AsyncViewState<T> extends State<AsyncView<T>> {
  late Future<T> _future = widget.load();

  @override
  void didUpdateWidget(covariant AsyncView<T> old) {
    super.didUpdateWidget(old);
    if (!listEquals(old.deps, widget.deps)) _future = widget.load();
  }

  Future<void> _reload() async {
    final f = widget.load();
    setState(() => _future = f);
    try {
      await f;
    } catch (_) {
      // Surfaced by the FutureBuilder.
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<T>(
    future: _future,
    builder: (context, snap) {
      final frame = widget.frame ?? (w) => w;
      // Keep showing stale data during a reload (pull-to-refresh).
      final waiting = snap.connectionState != ConnectionState.done;
      if (waiting && !snap.hasData) return frame(const LoadingState());
      if (snap.hasError) return frame(ErrorState(error: snap.error!, onRetry: _reload));
      return widget.builder(context, snap.data as T, _reload);
    },
  );
}
