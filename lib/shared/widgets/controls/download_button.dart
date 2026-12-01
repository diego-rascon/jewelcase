import 'package:jewelcase/shared/theme/theme_context.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Download button for album and playlist pages, in the theme's `primary`
/// once downloaded, like a favorited star. A placeholder for the layout:
/// downloads aren't built yet, so it does nothing and nothing is ever
/// [downloaded].
class DownloadButton extends StatelessWidget {
  const DownloadButton({super.key, this.downloaded = false});

  final bool downloaded;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: downloaded ? 'Downloaded' : 'Download',
    color: downloaded ? context.colors.primary : null,
    onPressed: () {},
    icon: Icon(downloaded ? LucideIcons.circleCheck : LucideIcons.download),
  );
}
