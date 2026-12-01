import 'dart:async';

import 'package:jewelcase/shared/services/art_colors.dart';
import 'package:jewelcase/shared/theme/art_palette.dart';
import 'package:material_ui/material_ui.dart';

/// Rebuilds with the art-derived scheme once it is ready, animating changes.
class ArtTinted extends StatefulWidget {
  const ArtTinted({super.key, required this.coverId, required this.builder});

  final String? coverId;
  final Widget Function(BuildContext context, ArtPalette? palette) builder;

  @override
  State<ArtTinted> createState() => _ArtTintedState();
}

class _ArtTintedState extends State<ArtTinted> {
  ArtPalette? _palette;

  @override
  void initState() {
    super.initState();
    _palette = ArtColors.cached(widget.coverId);
    unawaited(_resolve());
  }

  @override
  void didUpdateWidget(ArtTinted old) {
    super.didUpdateWidget(old);
    if (old.coverId != widget.coverId) unawaited(_resolve());
  }

  // The previous palette stays up until the new one is ready, so the colors
  // change once. A cover without usable art falls back to the neutral look.
  Future<void> _resolve() async {
    final id = widget.coverId;
    final palette = await ArtColors.resolve(context, id);
    if (mounted && id == widget.coverId && palette != _palette) setState(() => _palette = palette);
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _palette);
}
