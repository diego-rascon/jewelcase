import 'package:jewelcase/features/player/queue/queue_view.dart';
import 'package:jewelcase/shared/navigation/nav_controller.dart';
import 'package:jewelcase/shared/theme/theme_context.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Desktop: the queue along the right edge, toggled from the player bar.
/// The same material as the sidebar, mirrored.
class QueueSidebar extends StatelessWidget {
  const QueueSidebar({super.key});

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.surfaceContainerLow,
    shape: Border(left: BorderSide(color: context.colors.outlineVariant)),
    child: SafeArea(left: false, child: QueueView(onClose: context.read<NavController>().toggleQueue)),
  );
}
