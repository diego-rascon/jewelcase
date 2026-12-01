import 'package:material_ui/material_ui.dart';

/// Asks for a line of text; returns it trimmed, or `null` when cancelled.
Future<String?> promptText(BuildContext context, {required String title, String hint = '', String action = 'Save'}) =>
    showDialog<String>(
      context: context,
      builder: (context) => _PromptDialog(title: title, hint: hint, action: action),
    );

class _PromptDialog extends StatefulWidget {
  const _PromptDialog({required this.title, required this.hint, required this.action});

  final String title;
  final String hint;
  final String action;

  @override
  State<_PromptDialog> createState() => _PromptDialogState();
}

class _PromptDialogState extends State<_PromptDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() => Navigator.pop(context, _controller.text.trim());

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: TextField(
      controller: _controller,
      autofocus: true,
      decoration: InputDecoration(hintText: widget.hint),
      onSubmitted: (_) => _submit(),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
      FilledButton(onPressed: _submit, child: Text(widget.action)),
    ],
  );
}
