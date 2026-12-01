import 'package:jewelcase/shared/menus/menu_action.dart';
import 'package:jewelcase/shared/theme/icon_sizes.dart';
import 'package:jewelcase/shared/widgets/layout/list_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// Phones: [actions] in a sheet sliding up from the bottom; returns the one
/// picked.
Future<MenuAction?> showActionSheet(BuildContext context, List<MenuAction> actions) {
  // As in the popup, actions without an icon keep an empty slot when others
  // have one, so a select's labels stay aligned with its check.
  final slot = actions.any((a) => a.icon != null) ? const SizedBox(width: IconSizes.large) : null;
  return showListSheet<MenuAction>(
    context,
    builder: (context) => [
      for (final a in actions)
        ListTile(
          leading: a.icon == null ? slot : Icon(a.icon),
          title: Text(a.label),
          onTap: () => Navigator.pop(context, a),
        ),
    ],
  );
}
