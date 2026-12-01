import 'dart:async';

import 'package:jewelcase/shared/menus/action_sheet.dart';
import 'package:jewelcase/shared/menus/menu_action.dart';
import 'package:jewelcase/shared/menus/popup_menu.dart';
import 'package:jewelcase/shared/platform/window_layout.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Shows [actions] as a popup menu next to [anchor] (global coordinates) in
/// the wide layout, or as a sheet sliding up from the bottom on phones, and
/// runs the one picked.
Future<void> showActionMenu(BuildContext context, Rect anchor, List<MenuAction> actions) async {
  final selected = await pickMenuAction(context, anchor, actions);
  selected?.onSelected();
}

/// Shows [actions] like [showActionMenu] and returns the one picked without
/// running it.
Future<MenuAction?> pickMenuAction(BuildContext context, Rect anchor, List<MenuAction> actions) =>
    context.layout.wide ? showPopupMenu(context, anchor, actions) : showActionSheet(context, actions);

/// A select: shows [choices] next to the widget at [context], marking
/// [selected] with a check, and returns the choice picked.
Future<T?> pickChoice<T>(
  BuildContext context, {
  required List<T> choices,
  required T selected,
  required String Function(T) label,
}) async {
  T? picked;
  final action = await pickMenuAction(context, globalRect(context), [
    for (final c in choices) MenuAction(label(c), c == selected ? LucideIcons.check : null, () => picked = c),
  ]);
  action?.onSelected();
  return picked;
}

/// The global rect of [context]'s render box, to anchor a menu to.
Rect globalRect(BuildContext context) {
  final box = context.findRenderObject()! as RenderBox;
  return box.localToGlobal(Offset.zero) & box.size;
}
