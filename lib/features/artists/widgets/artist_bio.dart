import 'package:jewelcase/shared/theme/motion.dart';
import 'package:jewelcase/shared/theme/radii.dart';
import 'package:jewelcase/shared/theme/sizes.dart';
import 'package:jewelcase/shared/theme/theme_context.dart';
import 'package:material_ui/material_ui.dart';

/// The artist's biography, three lines until tapped.
class ArtistBio extends StatefulWidget {
  const ArtistBio({super.key, required this.text});

  static const _collapsedLines = 3;

  final String text;

  @override
  State<ArtistBio> createState() => _ArtistBioState();
}

class _ArtistBioState extends State<ArtistBio> {
  /// Looser than body text, for a long read.
  static const _lineHeight = 1.5;

  bool _expanded = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: Sizes.readableWidth),
    child: InkWell(
      borderRadius: Radii.sm,
      onTap: () => setState(() => _expanded = !_expanded),
      child: AnimatedSize(
        duration: Motion.medium,
        alignment: Alignment.topLeft,
        child: Text(
          widget.text,
          maxLines: _expanded ? null : ArtistBio._collapsedLines,
          overflow: _expanded ? null : TextOverflow.ellipsis,
          style: context.mutedText.bodyMedium?.copyWith(height: _lineHeight),
        ),
      ),
    ),
  );
}
