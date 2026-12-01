import 'package:material_ui/material_ui.dart';

/// Remembers the name of a navigator's top route.
class TopRouteObserver extends NavigatorObserver {
  TopRouteObserver(this._onChange);

  final VoidCallback _onChange;
  String? name;

  void _set(Route<dynamic>? top) {
    if (top?.settings.name == name) return;
    name = top?.settings.name;
    _onChange();
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) => _set(route);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => _set(previousRoute);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (newRoute?.isCurrent ?? false) _set(newRoute);
  }
}
