import 'dart:async';

import 'package:jewelcase/features/player/now_playing/action_row.dart';
import 'package:jewelcase/features/player/now_playing/grabber.dart';
import 'package:jewelcase/features/player/now_playing/now_playing_backdrop.dart';
import 'package:jewelcase/features/player/now_playing/now_playing_theme.dart';
import 'package:jewelcase/features/player/now_playing/player_panel.dart';
import 'package:jewelcase/features/player/now_playing/queue_panel.dart';
import 'package:jewelcase/features/player/now_playing/slide_drag.dart';
import 'package:jewelcase/features/player/queue/queue_view.dart';
import 'package:jewelcase/shared/models/song.dart';
import 'package:jewelcase/shared/platform/window_layout.dart';
import 'package:jewelcase/shared/state/player_controller.dart';
import 'package:jewelcase/shared/theme/icon_sizes.dart';
import 'package:jewelcase/shared/theme/motion.dart';
import 'package:jewelcase/shared/theme/palette.dart';
import 'package:jewelcase/shared/theme/radii.dart';
import 'package:jewelcase/shared/theme/sizes.dart';
import 'package:jewelcase/shared/theme/spacing.dart';
import 'package:jewelcase/shared/theme/theme_context.dart';
import 'package:jewelcase/shared/widgets/layout/bottom_inset.dart';
import 'package:jewelcase/shared/widgets/layout/side_panel.dart';
import 'package:jewelcase/shared/widgets/media/art_tinted.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Full-screen player over a blurred, darkened copy of the album art, with
/// the queue and accents tinted from the art's colors.
///
/// Both layouts stack the art, the title, the controls and a row of buttons
/// (lyrics, queue, more) in one centered column. The queue button opens a
/// floating side panel in the wide layout, and a sheet on phones, which can
/// also be dragged up from that row. Closes itself when the queue empties.
class NowPlayingScreen extends StatefulWidget {
  const NowPlayingScreen({super.key, this.initiallyShowQueue = false});

  final bool initiallyShowQueue;

  @override
  State<NowPlayingScreen> createState() => _NowPlayingScreenState();
}

class _NowPlayingScreenState extends State<NowPlayingScreen> {
  /// A release faster than this (px/s) opens or closes the queue sheet.
  static const _sheetFlingVelocity = 300.0;

  /// Whether the queue is open: the side panel (wide) or the sheet (phones).
  /// On phones it follows the sheet, so it's true while the sheet is partly up.
  late bool _showQueue = widget.initiallyShowQueue;

  final _sheet = DraggableScrollableController();
  late final _player = context.read<PlayerController>();

  /// Phones: a drag down that's sliding the whole player away.
  SlideDrag? _closeDrag;

  @override
  void initState() {
    super.initState();
    _sheet.addListener(_onSheetMoved);
    _player.addListener(_closeWhenEmpty);
  }

  @override
  void dispose() {
    _player.removeListener(_closeWhenEmpty);
    _sheet.dispose();
    super.dispose();
  }

  void _closeWhenEmpty() {
    if (_player.current == null && mounted) unawaited(Navigator.of(context).maybePop());
  }

  void _onSheetMoved() {
    final open = _sheet.size > 0.001;
    if (open != _showQueue) setState(() => _showQueue = open);
  }

  void _setQueue(bool show) {
    if (context.layout.wide) {
      setState(() => _showQueue = show);
    } else if (_sheet.isAttached) {
      unawaited(_sheet.animateTo(show ? 1 : 0, duration: Motion.medium, curve: Motion.enter));
    }
  }

  /// Drags the sheet by the button row at the bottom of the player.
  void _dragSheet(DragUpdateDetails d, double height) {
    if (_sheet.isAttached) _sheet.jumpTo((_sheet.size - d.primaryDelta! / height).clamp(0.0, 1.0));
  }

  void _settleSheet(DragEndDetails d) {
    if (!_sheet.isAttached) return;
    final v = d.primaryVelocity ?? 0;
    _setQueue(v.abs() > _sheetFlingVelocity ? v < 0 : _sheet.size > 0.4);
  }

  void _endCloseDrag(double velocity) {
    _closeDrag?.end(velocity);
    _closeDrag = null;
  }

  @override
  Widget build(BuildContext context) {
    final song = context.select<PlayerController, Song?>((p) => p.current);
    if (song == null) return const Scaffold(backgroundColor: Palette.black);
    final wide = context.layout.wide;
    return PopScope(
      // Back closes the queue sheet before the player.
      canPop: wide || !_showQueue,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _setQueue(false);
      },
      child: ArtTinted(
        coverId: song.coverArt,
        builder: (context, art) => Theme(
          data: nowPlayingTheme(context.theme, art?.accent),
          child: Builder(
            builder: (context) => Scaffold(
              backgroundColor: Palette.black,
              body: Stack(
                fit: StackFit.expand,
                children: [
                  NowPlayingBackdrop(song: song),
                  // Phones: the queue sheet reaches the bottom edge and pads
                  // for the home indicator itself.
                  SafeArea(bottom: wide, child: wide ? _wide(song) : _phone(context, song)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The buttons under the controls.
  Widget _actions(Song song) =>
      ActionRow(song: song, queueShown: _showQueue, onToggleQueue: () => _setQueue(!_showQueue));

  Widget _wide(Song song) => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: Space.xs),
              child: Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  tooltip: 'Close',
                  iconSize: IconSizes.large,
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(LucideIcons.chevronDown),
                ),
              ),
            ),
            Expanded(
              child: PlayerPanel(song: song, actions: _actions(song)),
            ),
          ],
        ),
      ),
      SidePanel(
        open: _showQueue,
        width: Sizes.queueWidth,
        child: QueuePanel(onClose: () => _setQueue(false)),
      ),
    ],
  );

  // Dragging down anywhere outside the queue sheet (which takes its own drags)
  // slides the player away with the finger.
  Widget _phone(BuildContext context, Song song) => GestureDetector(
    onVerticalDragStart: (_) => _closeDrag = SlideDrag.close(context),
    onVerticalDragUpdate: (d) => _closeDrag?.update(d),
    onVerticalDragEnd: (d) => _endCloseDrag(d.primaryVelocity ?? 0),
    onVerticalDragCancel: () => _endCloseDrag(0),
    child: Column(
      children: [
        // Takes no drags of its own, so dragging it down slides the player away.
        Grabber(label: 'Close', height: Space.huge, onTap: () => Navigator.of(context).pop()),
        Expanded(
          child: LayoutBuilder(
            builder: (context, c) => Stack(
              fit: StackFit.expand,
              children: [
                Column(
                  children: [
                    // The sheet covers the art, so it mustn't fly from there on close.
                    Expanded(
                      child: HeroMode(
                        enabled: !_showQueue,
                        child: PlayerPanel(
                          song: song,
                          // Dragging the button row up pulls the queue sheet
                          // with it; its buttons still take taps.
                          actions: GestureDetector(
                            onVerticalDragUpdate: (d) => _dragSheet(d, c.maxHeight),
                            onVerticalDragEnd: _settleSheet,
                            child: _actions(song),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: bottomInset(context)),
                  ],
                ),
                DraggableScrollableSheet(
                  controller: _sheet,
                  // Only read when the sheet is first built; it keeps its size after.
                  initialChildSize: _showQueue ? 1 : 0,
                  minChildSize: 0,
                  snap: true,
                  builder: (context, scroll) => Material(
                    color: nowPlayingSheetColor(context.colors),
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.sheet)),
                    ),
                    clipBehavior: Clip.antiAlias,
                    // Dragging the list down from its top closes the sheet.
                    child: QueueView(
                      controller: scroll,
                      header: Grabber(label: 'Hide queue', onTap: () => _setQueue(false)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
