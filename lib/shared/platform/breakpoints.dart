/// Window widths the layout changes at. Read them through [WindowLayout]
/// rather than comparing widths yourself.
abstract final class Breakpoints {
  /// From here: sidebar and floating player bar. Below: bottom tabs and mini
  /// player.
  static const wide = 840.0;

  /// From here the queue opens as a sidebar beside the content, leaving the
  /// content and the player bar enough room. Narrower windows show the queue
  /// in Now Playing instead.
  static const queueSidebar = 1140.0;

  /// Below this content width, card grids use smaller cards.
  static const compactGrid = 500.0;
}
