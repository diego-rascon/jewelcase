/// Fixed sizes shared by several components. A size only one component uses
/// stays a named constant on that component.
abstract final class Sizes {
  /// Covers at the start of a row: song rows, the player bar, the mini player.
  static const rowArt = 44.0;

  /// Round art in touch lists (the artist rows).
  static const avatar = 48.0;

  /// A button in a row of icon buttons ([smallIconButtons]).
  static const button = 40.0;

  /// A small round button ([compactIconButtons]).
  static const compactButton = 32.0;

  /// The Play button on page headers.
  static const largeButton = 48.0;

  /// The sidebar, and the cover on wide page headers.
  static const sidebarWidth = 232.0;

  /// The queue beside the content or Now Playing.
  static const queueWidth = 360.0;

  /// The height of a row of section text (the sidebar headings).
  static const headingRow = 28.0;

  /// The width text fields and other single controls stop growing at.
  static const fieldMaxWidth = 560.0;

  /// The width of pages of plain text and forms.
  static const readableWidth = 820.0;
}
