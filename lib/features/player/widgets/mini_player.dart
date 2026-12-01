import 'package:jewelcase/features/player/now_playing/now_playing_opener.dart';
import 'package:jewelcase/features/player/widgets/floating_card.dart';
import 'package:jewelcase/features/player/widgets/play_pause_button.dart';
import 'package:jewelcase/features/player/widgets/track_panel.dart';
import 'package:jewelcase/shared/actions/guarded.dart';
import 'package:jewelcase/shared/models/song.dart';
import 'package:jewelcase/shared/state/player_controller.dart';
import 'package:jewelcase/shared/theme/icon_sizes.dart';
import 'package:jewelcase/shared/theme/spacing.dart';
import 'package:jewelcase/shared/widgets/icons/filled_icon.dart';
import 'package:jewelcase/shared/widgets/icons/filled_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Phone: floating card above the tab bar. Tap to expand, or drag it up and
/// the player follows the finger.
class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    final hasSong = context.select<PlayerController, bool>((p) => p.current != null);
    if (!hasSong) return const SizedBox.shrink();
    return const Padding(
      padding: EdgeInsets.fromLTRB(Space.sm, 0, Space.sm, Space.xs),
      child: NowPlayingOpener(child: _MiniPlayerCard()),
    );
  }
}

/// The [MiniPlayer]'s card. It reads the current song itself, since Now
/// Playing draws a copy of it while opening and closing.
class _MiniPlayerCard extends StatelessWidget {
  const _MiniPlayerCard();

  static const _height = 60.0;

  @override
  Widget build(BuildContext context) {
    final p = context.read<PlayerController>();
    final song = context.select<PlayerController, Song?>((p) => p.current);
    return FloatingCard(
      height: _height,
      child: song == null
          ? null
          : IconButtonTheme(
              data: smallIconButtons,
              child: TrackPanel(
                song: song,
                padding: const EdgeInsets.fromLTRB(FloatingCard.artInset, Space.sm, Space.sm, Space.sm),
                trailing: [
                  const PlayPauseButton(),
                  IconButton(
                    tooltip: 'Next',
                    onPressed: () => guarded(context, p.next),
                    icon: const FilledIcon(FilledIcons.skipForward),
                  ),
                ],
              ),
            ),
    );
  }
}
