import 'dart:async';

import 'package:jewelcase/shared/menus/action_menu.dart';
import 'package:jewelcase/shared/menus/menu_action.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// "⋯" button that opens [actions] next to itself.
class MoreButton extends StatelessWidget {
  const MoreButton({super.key, required this.actions, this.size, this.color});

  /// Built when the menu opens, so the actions reflect the current state.
  final List<MenuAction> Function() actions;

  /// `null` takes the ambient [IconButtonTheme]'s size.
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'More',
    iconSize: size,
    color: color,
    icon: const Icon(LucideIcons.ellipsis),
    onPressed: () => unawaited(showActionMenu(context, globalRect(context), actions())),
  );
}
