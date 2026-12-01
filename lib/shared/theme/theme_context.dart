import 'package:material_ui/material_ui.dart';

/// Short access to the theme in scope.
extension ThemeContext on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => theme.colorScheme;
  TextTheme get text => theme.textTheme;

  /// [text] in the muted `onSurfaceVariant` color, for secondary text
  /// (subtitles, counts, durations).
  TextTheme get mutedText => text.apply(bodyColor: colors.onSurfaceVariant, displayColor: colors.onSurfaceVariant);
}
