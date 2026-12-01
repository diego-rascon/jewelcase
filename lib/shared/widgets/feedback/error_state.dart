import 'package:jewelcase/shared/widgets/feedback/empty_state.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// A failed load, with a retry button when it can be retried.
class ErrorState extends StatelessWidget {
  const ErrorState({super.key, required this.error, this.onRetry});

  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => EmptyState(
    icon: LucideIcons.cloudOff,
    title: 'Something went wrong',
    message: '$error',
    action: onRetry == null ? null : FilledButton.tonal(onPressed: onRetry, child: const Text('Try again')),
  );
}

/// A spinner centered in the space it gets.
class LoadingState extends StatelessWidget {
  const LoadingState({super.key});

  @override
  Widget build(BuildContext context) => const Center(child: CircularProgressIndicator());
}
