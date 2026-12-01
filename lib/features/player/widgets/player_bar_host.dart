import 'package:jewelcase/features/player/widgets/player_bar.dart';
import 'package:jewelcase/shared/state/player_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Desktop: lays [child] (the content area) out with the [PlayerBar]
/// floating over its bottom edge. The content's `MediaQuery` bottom padding
/// grows by the bar's footprint, so scroll views can end clear of it (see
/// `BottomInset`) and menus avoid opening underneath it.
class PlayerBarHost extends StatelessWidget {
  const PlayerBarHost({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final hasSong = context.select<PlayerController, bool>((p) => p.current != null);
    final mq = MediaQuery.of(context);
    final footprint = hasSong ? PlayerBar.height + PlayerBar.margin * 2 : 0.0;
    return Stack(
      children: [
        MediaQuery(
          data: mq.copyWith(padding: mq.padding.copyWith(bottom: mq.padding.bottom + footprint)),
          child: child,
        ),
        Positioned(
          left: PlayerBar.margin,
          right: PlayerBar.margin,
          bottom: PlayerBar.margin + mq.padding.bottom,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: PlayerBar.maxWidth),
              child: const PlayerBar(),
            ),
          ),
        ),
      ],
    );
  }
}
