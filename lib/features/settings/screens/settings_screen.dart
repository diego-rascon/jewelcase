import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:jewelcase/features/settings/widgets/library_picker.dart';
import 'package:jewelcase/features/settings/widgets/settings_group.dart';
import 'package:jewelcase/shared/actions/guarded.dart';
import 'package:jewelcase/shared/state/session_controller.dart';
import 'package:jewelcase/shared/theme/sizes.dart';
import 'package:jewelcase/shared/theme/theme_context.dart';
import 'package:jewelcase/shared/widgets/layout/gutter.dart';
import 'package:jewelcase/shared/widgets/layout/page_scaffold.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();
    final creds = session.credentials;
    return PageScaffold(
      title: 'Settings',
      slivers: [
        Gutter(
          rows: true,
          sliver: SliverList.list(
            children: [
              SettingsGroup(
                title: 'Server',
                children: [
                  ListTile(
                    leading: const Icon(LucideIcons.server),
                    title: Text(creds?.baseUrl ?? ''),
                    subtitle: Text('Signed in as ${creds?.username ?? ''}'),
                  ),
                ],
              ),
              const SettingsGroup(title: 'Library', children: [LibraryPicker()]),
              SettingsGroup(
                title: 'Storage',
                children: [
                  ListTile(
                    leading: const Icon(LucideIcons.image),
                    title: const Text('Clear artwork cache'),
                    onTap: () => guarded(context, () async {
                      await DefaultCacheManager().emptyCache();
                      PaintingBinding.instance.imageCache.clear();
                    }, success: 'Artwork cache cleared'),
                  ),
                ],
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: context.colors.error,
                  minimumSize: const Size.fromHeight(Sizes.largeButton),
                ),
                onPressed: () async {
                  Navigator.of(context).popUntil((r) => r.isFirst);
                  await session.signOut();
                },
                icon: const Icon(LucideIcons.logOut),
                label: const Text('Sign out'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
