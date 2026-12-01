/// The spacing scale, on a 4px grid. Every padding, margin and gap is one of
/// these; never a literal.
abstract final class Space {
  static const xxs = 2.0;
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 20.0;
  static const xxl = 24.0;
  static const xxxl = 32.0;
  static const huge = 40.0;

  /// Between the sections of a page (shelves, a header and its content).
  static const section = xxxl;

  /// How far list rows (song rows, menu rows) pad their content inside their
  /// rounded hover shape. Lists of rows sit this much outside the page gutter,
  /// so the rows' content lines up with the rest of the page.
  static const rowInset = sm;
}
