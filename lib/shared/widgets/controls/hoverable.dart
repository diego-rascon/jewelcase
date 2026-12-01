import 'package:material_ui/material_ui.dart';

/// Builds [builder] with whether the pointer is over it. Every hover effect
/// goes through here.
class Hoverable extends StatefulWidget {
  const Hoverable({super.key, required this.builder, this.cursor = MouseCursor.defer, this.child});

  final Widget Function(BuildContext context, bool hovered, Widget? child) builder;
  final MouseCursor cursor;

  /// Passed to [builder], for the part that doesn't change with hover.
  final Widget? child;

  @override
  State<Hoverable> createState() => _HoverableState();
}

class _HoverableState extends State<Hoverable> {
  bool _hovered = false;

  void _set(bool hovered) {
    if (hovered != _hovered) setState(() => _hovered = hovered);
  }

  @override
  Widget build(BuildContext context) => MouseRegion(
    cursor: widget.cursor,
    onEnter: (_) => _set(true),
    onExit: (_) => _set(false),
    child: widget.builder(context, _hovered, widget.child),
  );
}
