import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:jewelcase/app/app.dart';
import 'package:jewelcase/app/routes.dart';
import 'package:jewelcase/shared/navigation/nav_controller.dart';
import 'package:jewelcase/shared/services/library_repository.dart';
import 'package:jewelcase/shared/services/media_session.dart';
import 'package:jewelcase/shared/services/preferences.dart';
import 'package:jewelcase/shared/state/favorites_controller.dart';
import 'package:jewelcase/shared/state/player_controller.dart';
import 'package:jewelcase/shared/state/playlists_controller.dart';
import 'package:jewelcase/shared/state/session_controller.dart';
import 'package:just_audio_media_kit/just_audio_media_kit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // just_audio has no native Windows/Linux backend; use libmpv via media_kit.
  JustAudioMediaKit.ensureInitialized();

  final prefs = await Preferences.load();
  final session = SessionController(prefs);
  final player = PlayerController();
  final favorites = FavoritesController();
  final playlists = PlaylistsController();
  final library = LibraryRepository(session, playlists);

  try {
    await AudioService.init(
      builder: () => JewelcaseAudioHandler(player, () => session.clientOrNull),
      config: const AudioServiceConfig(
        androidNotificationChannelId: 'app.jewelcase.player.playback',
        androidNotificationChannelName: 'Playback',
        androidNotificationOngoing: true,
      ),
    );
  } catch (e) {
    debugPrint('Media session unavailable: $e');
  }

  // The controllers get the current client from here; they never read the
  // session themselves.
  session.addListener(() {
    final client = session.clientOrNull;
    player.attach(client);
    favorites.attach(client);
    playlists.attach(client);
  });
  unawaited(session.restore());

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: session),
        ChangeNotifierProvider.value(value: player),
        ChangeNotifierProvider.value(value: favorites),
        ChangeNotifierProvider.value(value: playlists),
        Provider.value(value: prefs),
        Provider.value(value: library),
        ChangeNotifierProvider(create: (_) => NavController(pageFor: pageFor)),
      ],
      child: const JewelcaseApp(),
    ),
  );
}
