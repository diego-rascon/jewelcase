import 'package:material_ui/material_ui.dart';

/// One row of a context menu or select.
class MenuAction {
  const MenuAction(this.label, this.icon, this.onSelected);

  final String label;

  /// Leaves an empty slot in a menu when null, e.g. for the unchecked
  /// choices of a select.
  final IconData? icon;
  final VoidCallback onSelected;
}
