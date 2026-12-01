import 'package:jewelcase/app/shell/sidebar_item.dart';
import 'package:jewelcase/app/shell/sidebar_playlists.dart';
import 'package:jewelcase/shared/actions/playlist_actions.dart';
import 'package:jewelcase/shared/navigation/destination.dart';
import 'package:jewelcase/shared/navigation/nav_controller.dart';
import 'package:jewelcase/shared/theme/icon_sizes.dart';
import 'package:jewelcase/shared/theme/sizes.dart';
import 'package:jewelcase/shared/theme/spacing.dart';
import 'package:jewelcase/shared/theme/theme_context.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Desktop: the sections, then every playlist under a "Playlists" heading.
/// One step lighter than the content, with a hairline edge between them.
class Sidebar extends StatelessWidget {
  const Sidebar({super.key});

  @override
  Widget build(BuildContext context) {
    final nav = context.read<NavController>();
    final current = context.select<NavController, Destination>((n) => n.current);
    final scheme = context.colors;
    Widget item(Destination d) =>
        SidebarItem(selected: current == d, onTap: () => nav.select(d), leading: Icon(d.icon), label: d.label);

    // A Material (not a plain colored box) so the items can paint their ink.
    return Material(
      color: scheme.surfaceContainerLow,
      shape: Border(right: BorderSide(color: scheme.outlineVariant)),
      child: SizedBox(
        width: Sizes.sidebarWidth,
        child: SafeArea(
          right: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: Space.md),
              item(Destination.home),
              item(Destination.search),
              const SidebarHeading('Library'),
              item(Destination.albums),
              item(Destination.artists),
              item(Destination.songs),
              item(Destination.genres),
              SidebarHeading(
                'Playlists',
                trailing: IconButtonTheme(
                  data: compactIconButtons,
                  child: IconButton(
                    tooltip: 'New playlist',
                    color: scheme.onSurfaceVariant,
                    onPressed: () => createPlaylist(context),
                    icon: const Icon(LucideIcons.plus),
                  ),
                ),
              ),
              const Expanded(child: SidebarPlaylists()),
            ],
          ),
        ),
      ),
    );
  }
}
