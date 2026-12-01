import 'package:jewelcase/shared/actions/guarded.dart';
import 'package:jewelcase/shared/menus/action_menu.dart';
import 'package:jewelcase/shared/state/session_controller.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Lets the user scope browsing to one Navidrome library (music folder), or
/// says there's only one.
class LibraryPicker extends StatelessWidget {
  const LibraryPicker({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();
    if (session.libraries.length < 2) {
      return const ListTile(
        leading: Icon(LucideIcons.libraryBig),
        title: Text('All music'),
        subtitle: Text('Your server has a single library'),
      );
    }
    // '' stands for all libraries: `pickChoice` returns null when cancelled.
    final names = {'': 'All libraries', for (final l in session.libraries) l.id: l.name};
    final current = session.libraryId ?? '';
    return Builder(
      // Its own context, so the select opens next to the row.
      builder: (context) => ListTile(
        leading: const Icon(LucideIcons.libraryBig),
        title: Text(names[current] ?? names['']!, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: const Text('Tap to switch'),
        trailing: const Icon(LucideIcons.chevronsUpDown),
        onTap: () async {
          final picked = await pickChoice(
            context,
            choices: names.keys.toList(),
            selected: current,
            label: (id) => names[id]!,
          );
          if (picked != null && picked != current && context.mounted) {
            await guarded(context, () => session.selectLibrary(picked.isEmpty ? null : picked));
          }
        },
      ),
    );
  }
}
