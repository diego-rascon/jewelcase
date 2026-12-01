import 'package:jewelcase/shared/menus/action_menu.dart';
import 'package:jewelcase/shared/menus/menu_action.dart';
import 'package:material_ui/material_ui.dart';

/// Adds right-click (desktop) and long-press (touch) menus to [child].
class ContextMenuRegion extends StatelessWidget {
  const ContextMenuRegion({super.key, required this.actions, required this.child});

  final List<MenuAction> Function() actions;
  final Widget child;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onSecondaryTapUp: (d) => showActionMenu(context, d.globalPosition & Size.zero, actions()),
    onLongPressStart: (d) => showActionMenu(context, d.globalPosition & Size.zero, actions()),
    child: child,
  );
}
