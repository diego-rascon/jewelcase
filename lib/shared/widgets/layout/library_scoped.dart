import 'package:jewelcase/shared/state/session_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Starts [child] over, state and all, whenever the selected library
/// changes: for screens that load as they go (paged lists).
class LibraryScoped extends StatelessWidget {
  const LibraryScoped({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final libraryId = context.select<SessionController, String?>((s) => s.libraryId);
    return KeyedSubtree(key: ValueKey(libraryId), child: child);
  }
}
