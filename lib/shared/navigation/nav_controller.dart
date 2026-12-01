import 'dart:async';

import 'package:jewelcase/shared/navigation/app_route.dart';
import 'package:jewelcase/shared/navigation/destination.dart';
import 'package:jewelcase/shared/navigation/top_route_observer.dart';
import 'package:jewelcase/shared/platform/window_layout.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Each destination keeps its own navigation stack so detail pages open
/// inside the content area, keeping the sidebar and player visible.
class NavController extends ChangeNotifier {
  /// [pageFor] builds each route's page (`app/routes.dart`).
  NavController({required this.pageFor});

  final Widget Function(AppRoute route) pageFor;

  final rootKey = GlobalKey<NavigatorState>();
  final _keys = {for (final d in Destination.values) d: GlobalKey<NavigatorState>()};
  late final _observers = {for (final d in Destination.values) d: TopRouteObserver(_topChanged)};

  Destination _selected = Destination.home;

  /// The section on screen. Which sections exist depends on the layout, read
  /// from the window so it is also correct in event handlers.
  Destination get current {
    final wide = WindowLayout.ofWindow().wide;
    if (!wide && Destination.libraryTabs.contains(_selected)) return Destination.library;
    if (wide && _selected == Destination.library) return Destination.albums;
    return _selected;
  }

  GlobalKey<NavigatorState> keyFor(Destination d) => _keys[d]!;

  NavigatorObserver observerFor(Destination d) => _observers[d]!;

  /// Route name of the page on top of the visible section, if it has one
  /// ([AppRoute.name]).
  String? get topRouteName => _observers[current]!.name;

  bool _notifyScheduled = false;

  // Observers fire in the middle of a navigator update, so notify afterwards.
  void _topChanged() {
    if (_notifyScheduled) return;
    _notifyScheduled = true;
    scheduleMicrotask(() {
      _notifyScheduled = false;
      notifyListeners();
    });
  }

  bool _queueOpen = false;

  /// Desktop: whether the queue sidebar is open (see `AppShell`).
  bool get queueOpen => _queueOpen;

  void toggleQueue() {
    _queueOpen = !_queueOpen;
    notifyListeners();
  }

  int _selections = 0;

  /// Counts picks from the sidebar or tabs ([select]), so a screen can tell
  /// it was just picked, even when its section was already showing.
  int get selections => _selections;

  void select(Destination d) {
    _selections++;
    if (d == current) {
      keyFor(d).currentState?.popUntil((r) => r.isFirst);
    }
    _selected = d;
    notifyListeners();
  }

  /// Opens [route] in the current section, closing full-screen overlays such
  /// as Now Playing first.
  void open(AppRoute route) {
    _closeOverlays();
    unawaited(keyFor(current).currentState?.push(_pageRoute(route)));
  }

  /// Switches to section [d] and shows [route] directly on top of its root
  /// screen, unless it is already on top there.
  void openIn(Destination d, AppRoute route) {
    _closeOverlays();
    final alreadyOpen = d == current && route.name != null && topRouteName == route.name;
    _selected = d;
    notifyListeners();
    if (alreadyOpen) return;
    void show() {
      final nav = keyFor(d).currentState;
      if (nav == null) return;
      nav.popUntil((r) => r.isFirst);
      unawaited(nav.push(_pageRoute(route)));
    }

    // A section's navigator is only built on its first visit.
    if (keyFor(d).currentState != null) {
      show();
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => show());
    }
  }

  void _closeOverlays() => rootKey.currentState?.popUntil((r) => r.isFirst);

  Route<void> _pageRoute(AppRoute route) => MaterialPageRoute<void>(
    settings: RouteSettings(name: route.name),
    builder: (_) => pageFor(route),
  );

  /// Handles the system back gesture for the visible section.
  bool pop() {
    final nav = keyFor(current).currentState;
    if (nav == null || !nav.canPop()) return false;
    nav.pop();
    return true;
  }
}

extension Navigate on BuildContext {
  /// Opens [route] in the current section (see [NavController.open]).
  void open(AppRoute route) => read<NavController>().open(route);
}
