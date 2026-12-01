import 'package:jewelcase/shared/theme/sizes.dart';
import 'package:material_ui/material_ui.dart';

/// The app's icon sizes. Give an icon one of these rather than a number, so
/// icons in the same role match everywhere. Material's default, 24, is the
/// large size: an icon or [IconButton] with no size set gets it.
abstract final class IconSizes {
  /// Sort arrows beside a column label.
  static const xsmall = 14.0;

  /// Beside a line of text: sidebar items, desktop menu rows, inline labels.
  static const small = 18.0;

  /// Rows of buttons ([smallIconButtons]) and song-row indicators. Also the
  /// slot a [small] icon sits centered in, so labels line up.
  static const medium = 20.0;

  /// Standalone buttons and touch lists (the phone menu sheet), and every
  /// button in Now Playing besides its playback controls.
  static const large = 24.0;

  /// Now Playing's previous, play/pause and next, the one place controls run
  /// bigger.
  static const xlarge = 32.0;

  /// Empty and error states.
  static const hero = 56.0;
}

/// The standard size for a row of icon buttons (the player bars, the album
/// and playlist page actions): [IconSizes.medium] icons in [Sizes.button]
/// buttons, side by side, so the icons line up and sit evenly apart. Wrap the
/// row in an [IconButtonTheme] with this, and leave the buttons' own
/// `iconSize` unset.
final smallIconButtons = IconButtonThemeData(
  style: IconButton.styleFrom(
    iconSize: IconSizes.medium,
    fixedSize: const Size.square(Sizes.button),
    padding: EdgeInsets.zero,
  ),
);

/// Compact round buttons: [IconSizes.small] icons in [Sizes.compactButton]
/// buttons (the card hover buttons, the sidebar's "New playlist").
final compactIconButtons = IconButtonThemeData(
  style: IconButton.styleFrom(
    iconSize: IconSizes.small,
    fixedSize: const Size.square(Sizes.compactButton),
    minimumSize: Size.zero,
    padding: EdgeInsets.zero,
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
  ),
);
