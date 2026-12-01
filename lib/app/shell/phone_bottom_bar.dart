import 'package:jewelcase/features/player/widgets/mini_player.dart';
import 'package:jewelcase/shared/navigation/destination.dart';
import 'package:jewelcase/shared/navigation/nav_controller.dart';
import 'package:jewelcase/shared/widgets/layout/frosted.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Phones: the mini player over the frosted tab bar. Both float over the
/// content, which scrolls under them so their blur has something to show;
/// they share one backdrop, so it's sampled once. The gaps around the mini
/// player card don't take hits, so taps there reach the content.
class PhoneBottomBar extends StatelessWidget {
  const PhoneBottomBar({super.key});

  @override
  Widget build(BuildContext context) {
    final nav = context.read<NavController>();
    final current = context.select<NavController, Destination>((n) => n.current);
    return BackdropGroup(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const MiniPlayer(),
          Frosted(
            borderRadius: BorderRadius.zero,
            edge: FrostedEdge.top,
            child: NavigationBar(
              selectedIndex: Destination.tabs.indexOf(current).clamp(0, Destination.tabs.length - 1),
              onDestinationSelected: (i) => nav.select(Destination.tabs[i]),
              destinations: [
                for (final d in Destination.tabs) NavigationDestination(icon: Icon(d.icon), label: d.label),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
