import 'package:jewelcase/app/shell/phone_bottom_bar.dart';
import 'package:jewelcase/app/shell/queue_sidebar.dart';
import 'package:jewelcase/app/shell/sections.dart';
import 'package:jewelcase/app/shell/sidebar.dart';
import 'package:jewelcase/features/player/widgets/player_bar_host.dart';
import 'package:jewelcase/shared/navigation/destination.dart';
import 'package:jewelcase/shared/navigation/nav_controller.dart';
import 'package:jewelcase/shared/platform/window_layout.dart';
import 'package:jewelcase/shared/state/player_controller.dart';
import 'package:jewelcase/shared/theme/sizes.dart';
import 'package:jewelcase/shared/widgets/layout/side_panel.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Adaptive app frame: sidebar + player bar (+ queue sidebar) in the wide
/// layout, bottom tabs + mini player on phones.
class AppShell extends StatelessWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context) {
    final nav = context.read<NavController>();
    final current = context.select<NavController, Destination>((n) => n.current);
    final layout = context.layout;
    final content = NavigatorPopHandler(
      onPopWithResult: (_) => nav.pop(),
      child: Sections(current: current),
    );
    if (!layout.wide) {
      // With `extendBody`, the content's `MediaQuery` bottom padding covers
      // the bottom bar (see `BottomInset`).
      return Scaffold(extendBody: true, body: content, bottomNavigationBar: const PhoneBottomBar());
    }
    final queueOpen = context.select<NavController, bool>((n) => n.queueOpen);
    final hasSong = context.select<PlayerController, bool>((p) => p.current != null);
    return Scaffold(
      body: Row(
        children: [
          const Sidebar(),
          Expanded(
            child: ClipRect(child: PlayerBarHost(child: content)),
          ),
          SidePanel(
            open: queueOpen && hasSong && layout.fitsQueueSidebar,
            width: Sizes.queueWidth,
            child: const QueueSidebar(),
          ),
        ],
      ),
    );
  }
}
