import 'package:jewelcase/app/routes.dart';
import 'package:jewelcase/shared/navigation/destination.dart';
import 'package:jewelcase/shared/navigation/nav_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Keeps one navigator per section alive (built on first visit) so switching
/// sections preserves scroll position and history.
class Sections extends StatefulWidget {
  const Sections({super.key, required this.current});

  final Destination current;

  @override
  State<Sections> createState() => _SectionsState();
}

class _SectionsState extends State<Sections> {
  final _visited = <Destination>{};

  @override
  Widget build(BuildContext context) {
    final nav = context.read<NavController>();
    _visited.add(widget.current);
    return Stack(
      fit: StackFit.expand,
      children: [
        for (final d in Destination.values)
          if (_visited.contains(d))
            Offstage(
              offstage: d != widget.current,
              child: TickerMode(
                enabled: d == widget.current,
                child: HeroControllerScope.none(
                  child: Navigator(
                    key: nav.keyFor(d),
                    observers: [nav.observerFor(d)],
                    onGenerateRoute: (_) => MaterialPageRoute<void>(builder: (_) => rootFor(d)),
                  ),
                ),
              ),
            ),
      ],
    );
  }
}
