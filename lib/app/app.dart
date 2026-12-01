import 'package:jewelcase/app/shell/app_shell.dart';
import 'package:jewelcase/app/shell/playback_shortcuts.dart';
import 'package:jewelcase/features/auth/screens/login_screen.dart';
import 'package:jewelcase/shared/navigation/nav_controller.dart';
import 'package:jewelcase/shared/state/session_controller.dart';
import 'package:jewelcase/shared/theme/app_theme.dart';
import 'package:jewelcase/shared/theme/motion.dart';
import 'package:jewelcase/shared/widgets/feedback/error_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class JewelcaseApp extends StatelessWidget {
  const JewelcaseApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Jewelcase',
    debugShowCheckedModeBanner: false,
    navigatorKey: context.read<NavController>().rootKey,
    theme: buildTheme(),
    builder: (context, child) => PlaybackShortcuts(child: child!),
    home: const _Gate(),
  );
}

/// The login screen, or the app once signed in.
class _Gate extends StatelessWidget {
  const _Gate();

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();
    final Widget child;
    if (session.isRestoring) {
      child = const Scaffold(body: LoadingState());
    } else if (!session.isSignedIn) {
      child = const LoginScreen();
    } else {
      // Keyed by account, so signing into another one starts fresh.
      child = AppShell(key: ValueKey(session.credentials!.accountKey));
    }
    return AnimatedSwitcher(duration: Motion.medium, child: child);
  }
}
