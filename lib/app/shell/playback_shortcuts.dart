import 'dart:async';

import 'package:flutter/services.dart';
import 'package:jewelcase/shared/actions/guarded.dart';
import 'package:jewelcase/shared/state/player_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Space = play/pause, Ctrl/⌘ + ←/→ = previous/next, plus hardware media
/// keys. Ignored while typing in a text field. Sits above the app navigator
/// so it also works on full-screen routes like Now Playing.
class PlaybackShortcuts extends StatelessWidget {
  const PlaybackShortcuts({super.key, required this.child});

  final Widget child;

  static bool get _typing {
    final focused = FocusManager.instance.primaryFocus?.context;
    return focused != null &&
        (focused.widget is EditableText || focused.findAncestorWidgetOfExactType<EditableText>() != null);
  }

  @override
  Widget build(BuildContext context) {
    final player = context.read<PlayerController>();
    VoidCallback run(Future<void> Function() action) => () {
      if (!_typing) unawaited(guarded(context, action));
    };
    final playPause = run(player.togglePlay);
    final next = run(player.next);
    final previous = run(player.previous);
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.space): playPause,
        const SingleActivator(LogicalKeyboardKey.mediaPlayPause): playPause,
        const SingleActivator(LogicalKeyboardKey.mediaTrackNext): next,
        const SingleActivator(LogicalKeyboardKey.arrowRight, control: true): next,
        const SingleActivator(LogicalKeyboardKey.arrowRight, meta: true): next,
        const SingleActivator(LogicalKeyboardKey.mediaTrackPrevious): previous,
        const SingleActivator(LogicalKeyboardKey.arrowLeft, control: true): previous,
        const SingleActivator(LogicalKeyboardKey.arrowLeft, meta: true): previous,
      },
      child: Focus(autofocus: true, child: child),
    );
  }
}
