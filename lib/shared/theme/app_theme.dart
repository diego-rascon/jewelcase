import 'package:jewelcase/shared/theme/color_tokens.dart';
import 'package:jewelcase/shared/theme/icon_sizes.dart';
import 'package:jewelcase/shared/theme/palette.dart';
import 'package:jewelcase/shared/theme/radii.dart';
import 'package:jewelcase/shared/theme/sizes.dart';
import 'package:jewelcase/shared/theme/spacing.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// The app is dark-only and neutral: white and soft, untinted grays in the
/// spirit of Apple's dark mode. Content sits on a mid-dark gray; chrome (the
/// sidebar, the phone tab bar) is one step lighter. White is the accent
/// (selection, active controls, filled buttons). Only Now Playing and the
/// album and playlist page headers take colors from the art.
///
/// Component styles live here, so widgets don't restyle buttons, fields or
/// bars themselves.
ThemeData buildTheme() {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: Colors.grey,
        brightness: Brightness.dark,
        dynamicSchemeVariant: DynamicSchemeVariant.monochrome,
      ).copyWith(
        primary: Palette.white,
        onPrimary: Palette.black,
        primaryContainer: Palette.gray700,
        onPrimaryContainer: Palette.white,
        inversePrimary: Palette.black,
        secondary: Palette.gray300,
        onSecondary: Palette.black,
        secondaryContainer: Palette.gray750,
        onSecondaryContainer: Palette.white,
        error: Palette.red,
        onError: Palette.white,
        errorContainer: Palette.redDark,
        onErrorContainer: Palette.redLight,
        surfaceTint: Colors.transparent,
        // Darkest to lightest. `surface` is the content background;
        // `surfaceContainerLow` is the chrome around it.
        surfaceContainerLowest: Palette.gray950,
        surface: Palette.gray900,
        surfaceContainerLow: Palette.gray850,
        surfaceContainer: Palette.gray800,
        surfaceContainerHigh: Palette.gray750,
        surfaceContainerHighest: Palette.gray700,
        onSurface: Palette.white,
        onSurfaceVariant: Palette.gray400,
        outline: Palette.gray500,
        outlineVariant: Palette.gray750, // hairline borders and separators
        inverseSurface: Palette.gray100,
        onInverseSurface: Palette.gray900,
      );

  final base = ThemeData(colorScheme: scheme, brightness: Brightness.dark, useMaterial3: true);
  final plain = base.textTheme.apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);
  final text = plain.copyWith(
    displaySmall: plain.displaySmall?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -1),
    headlineMedium: plain.headlineMedium?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.5),
    headlineSmall: plain.headlineSmall?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.3),
    titleLarge: plain.titleLarge?.copyWith(fontWeight: FontWeight.w700),
    titleMedium: plain.titleMedium?.copyWith(fontWeight: FontWeight.w600),
  );
  // The label of the app's big buttons (Play, Connect).
  final buttonLabel = text.titleMedium;
  const roundedMd = RoundedRectangleBorder(borderRadius: Radii.md);

  return base.copyWith(
    scaffoldBackgroundColor: scheme.surface,
    textTheme: text,
    // The icons Material widgets add themselves (an AppBar's back button).
    actionIconTheme: ActionIconThemeData(
      backButtonIconBuilder: (_) => const Icon(LucideIcons.chevronLeft),
      closeButtonIconBuilder: (_) => const Icon(LucideIcons.x),
      drawerButtonIconBuilder: (_) => const Icon(LucideIcons.menu),
      endDrawerButtonIconBuilder: (_) => const Icon(LucideIcons.menu),
    ),
    // Clear, so pages keep the content's background (or their art-tinted
    // header) under the bar. The page's name sits right after the back
    // button, as big as a top-level page title.
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleSpacing: 0,
      titleTextStyle: text.headlineMedium,
    ),
    // The phone tab bar's background is the `Frosted` it sits in (`AppShell`).
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.transparent,
      elevation: 0,
      indicatorColor: scheme.toggledFill,
      height: 68,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
    ),
    listTileTheme: const ListTileThemeData(shape: roundedMd),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(textStyle: buttonLabel, minimumSize: const Size(0, Sizes.largeButton)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerHigh,
      border: const OutlineInputBorder(borderRadius: Radii.md, borderSide: BorderSide.none),
      contentPadding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.md),
    ),
    chipTheme: ChipThemeData(
      shape: const RoundedRectangleBorder(borderRadius: Radii.full),
      side: BorderSide.none,
      backgroundColor: scheme.surfaceContainerHigh,
      selectedColor: scheme.primary,
      labelStyle: text.labelLarge,
      secondaryLabelStyle: text.labelLarge?.copyWith(color: scheme.onPrimary),
      checkmarkColor: scheme.onPrimary,
      // Material's chip icon size, named, so chips match the menus.
      iconTheme: IconThemeData(size: IconSizes.small, color: scheme.primary),
    ),
    // Rows of the popup menus (`showPopupMenu`): inset and rounded instead of
    // edge-to-edge 48px ones.
    menuButtonTheme: MenuButtonThemeData(
      style: ButtonStyle(
        shape: const WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: Radii.sm)),
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: Space.md)),
        minimumSize: const WidgetStatePropertyAll(Size(168, 40)),
        textStyle: WidgetStatePropertyAll(text.labelLarge),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      showDragHandle: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.sheet))),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    progressIndicatorTheme: const ProgressIndicatorThemeData(strokeCap: StrokeCap.round),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
      },
    ),
  );
}
