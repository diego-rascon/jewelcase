import 'package:flutter/gestures.dart' show TapGestureRecognizer;
import 'package:material_ui/material_ui.dart';

/// A piece of a [LinkText]; with [onTap] it's a link.
class LinkPart {
  const LinkPart(this.text, [this.onTap]);

  final String text;
  final VoidCallback? onTap;
}

/// Text whose [parts] open something on tap and underline on hover, joined
/// by [separator] (e.g. "Artist — Album"). Every text link goes through here.
class LinkText extends StatefulWidget {
  const LinkText(this.parts, {super.key, this.separator = '', this.style, this.linkStyle, this.maxLines = 1});

  /// A single link.
  LinkText.single(String text, {super.key, VoidCallback? onTap, this.style, this.linkStyle, this.maxLines = 1})
    : parts = [LinkPart(text, onTap)],
      separator = '';

  final List<LinkPart> parts;
  final String separator;
  final TextStyle? style;

  /// Merged into [style] for the parts that are links.
  final TextStyle? linkStyle;

  /// `null` lets the text wrap.
  final int? maxLines;

  @override
  State<LinkText> createState() => _LinkTextState();
}

class _LinkTextState extends State<LinkText> {
  List<TapGestureRecognizer> _taps = const [];
  int? _hovered;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(LinkText old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    for (final t in _taps) {
      t.dispose();
    }
    _taps = [for (final p in widget.parts) TapGestureRecognizer()..onTap = p.onTap];
  }

  @override
  void dispose() {
    for (final t in _taps) {
      t.dispose();
    }
    super.dispose();
  }

  InlineSpan _part(int i) {
    final part = widget.parts[i];
    if (part.onTap == null) return TextSpan(text: part.text);
    return TextSpan(
      text: part.text,
      recognizer: _taps[i],
      mouseCursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = i),
      onExit: (_) => setState(() => _hovered = null),
      style: (widget.linkStyle ?? const TextStyle()).copyWith(
        decoration: _hovered == i ? TextDecoration.underline : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        for (var i = 0; i < widget.parts.length; i++) ...[if (i > 0) TextSpan(text: widget.separator), _part(i)],
      ],
    ),
    maxLines: widget.maxLines,
    overflow: widget.maxLines == null ? null : TextOverflow.ellipsis,
    style: widget.style,
  );
}
