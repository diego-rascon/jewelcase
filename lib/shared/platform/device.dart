import 'package:flutter/foundation.dart';

/// What the device can do, independent of the window size: the one place
/// platform checks are made. Layout decisions go through `WindowLayout`.
abstract final class Device {
  /// Windows, macOS and Linux.
  static bool get isDesktop => switch (defaultTargetPlatform) {
    TargetPlatform.linux || TargetPlatform.macOS || TargetPlatform.windows => true,
    TargetPlatform.android || TargetPlatform.iOS || TargetPlatform.fuchsia => false,
  };

  /// A mouse: hover-only affordances (row buttons that appear on hover) are
  /// usable. Touch devices show them all the time instead.
  static bool get hasHover => isDesktop;

  /// Physical volume buttons, so the app shows no volume slider.
  static bool get hasHardwareVolume => !isDesktop;
}
