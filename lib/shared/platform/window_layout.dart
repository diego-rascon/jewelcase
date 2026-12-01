import 'package:jewelcase/shared/platform/breakpoints.dart';
import 'package:jewelcase/shared/theme/spacing.dart';
import 'package:material_ui/material_ui.dart';

/// How the app is laid out at the current window size: the one place width
/// decisions are made. In widgets read it with `context.layout`; without a
/// layout context (event handlers, controllers) use [WindowLayout.ofWindow].
///
/// Device capabilities that don't depend on the window (hover, hardware
/// volume) are on [Device].
@immutable
class WindowLayout {
  const WindowLayout._(this.width);

  factory WindowLayout.of(BuildContext context) => WindowLayout._(MediaQuery.sizeOf(context).width);

  /// From the app's window, for code that has no [BuildContext].
  factory WindowLayout.ofWindow() {
    final view = WidgetsBinding.instance.platformDispatcher.implicitView;
    return WindowLayout._(view == null ? Breakpoints.wide : view.physicalSize.width / view.devicePixelRatio);
  }

  final double width;

  /// Sidebar and player bar; otherwise bottom tabs and mini player.
  bool get wide => width >= Breakpoints.wide;

  /// Whether the queue fits beside the content as a sidebar.
  bool get fitsQueueSidebar => width >= Breakpoints.queueSidebar;

  /// The horizontal padding of page content.
  double get gutter => wide ? Space.xxxl : Space.lg;

  /// [wide] or [phone], by layout, for values that differ between the two.
  T pick<T>({required T phone, required T wide}) => this.wide ? wide : phone;
}

extension WindowLayoutContext on BuildContext {
  /// The layout at the window's current size. Rebuilds on resize.
  WindowLayout get layout => WindowLayout.of(this);
}
