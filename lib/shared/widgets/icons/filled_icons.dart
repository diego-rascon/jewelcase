import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_drawing/path_drawing.dart';

/// Lucide icons that can be drawn filled. Lucide ships outlines only, so each
/// icon here pairs its outline glyph with its SVG path data copied from
/// lucide.dev (a `<rect>` rewritten as a path). The path is painted filled and
/// stroked at Lucide's 2px width, so it keeps the outline's size and rounded
/// corners. To add one, add an entry here.
abstract final class FilledIcons {
  static const star = FilledIconData(
    LucideIcons.star,
    'M11.525 2.295a.53.53 0 0 1 .95 0l2.31 4.679a2.123 2.123 0 0 0 1.595 1.16l5.166.756'
    'a.53.53 0 0 1 .294.904l-3.736 3.638a2.123 2.123 0 0 0-.611 1.878l.882 5.14a.53.53 0 0 1-.771.56'
    'l-4.618-2.428a2.122 2.122 0 0 0-1.973 0L6.396 21.01a.53.53 0 0 1-.77-.56l.881-5.139'
    'a2.122 2.122 0 0 0-.611-1.879L2.16 9.795a.53.53 0 0 1 .294-.906l5.165-.755a2.122 2.122 0 0 0 1.597-1.16z',
  );
  static const play = FilledIconData(
    LucideIcons.play,
    'M5 5a2 2 0 0 1 3.008-1.728l11.997 6.998a2 2 0 0 1 .003 3.458l-12 7A2 2 0 0 1 5 19z',
  );
  static const pause = FilledIconData(
    LucideIcons.pause,
    'M6 3h3a1 1 0 0 1 1 1v16a1 1 0 0 1-1 1H6a1 1 0 0 1-1-1V4a1 1 0 0 1 1-1z'
    'M15 3h3a1 1 0 0 1 1 1v16a1 1 0 0 1-1 1h-3a1 1 0 0 1-1-1V4a1 1 0 0 1 1-1z',
  );
  static const skipBack = FilledIconData(
    LucideIcons.skipBack,
    'M17.971 4.285A2 2 0 0 1 21 6v12a2 2 0 0 1-3.029 1.715l-9.997-5.998a2 2 0 0 1-.003-3.432zM3 20V4',
  );
  static const skipForward = FilledIconData(
    LucideIcons.skipForward,
    'M21 4v16M6.029 4.285A2 2 0 0 0 3 6v12a2 2 0 0 0 3.029 1.715l9.997-5.998a2 2 0 0 0 .003-3.432z',
  );

  static const all = [star, play, pause, skipBack, skipForward];
}

/// A Lucide [outline] glyph and its SVG path data on Lucide's 24×24 grid,
/// parsed once on first use.
class FilledIconData {
  const FilledIconData(this.outline, this.pathData);

  final IconData outline;
  final String pathData;

  static final _paths = <String, Path>{};

  Path get path => _paths[pathData] ??= parseSvgPathData(pathData);
}
