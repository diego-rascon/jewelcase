import 'package:material_ui/material_ui.dart';

/// Shows [message] in a snackbar, replacing the one on screen.
void toast(BuildContext context, String message) => _toast(ScaffoldMessenger.maybeOf(context), message);

// Takes the messenger rather than a context, so callers can look it up
// before an await.
void _toast(ScaffoldMessengerState? messenger, String message) => messenger
  ?..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(message)));

/// Runs [action], reporting failures as a snackbar instead of crashing, and
/// [success] once it's done. Every user-triggered API or player call goes
/// through here.
Future<void> guarded(BuildContext context, Future<void> Function() action, {String? success}) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  try {
    await action();
    if (success != null) _toast(messenger, success);
  } catch (e) {
    _toast(messenger, '$e');
  }
}
