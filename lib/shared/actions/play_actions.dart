import 'package:jewelcase/shared/actions/guarded.dart';
import 'package:jewelcase/shared/models/song.dart';
import 'package:jewelcase/shared/state/player_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Loads the songs of something played as a whole (see `LibraryRepository`).
typedef SongsLoader = Future<List<Song>> Function();

/// Plays the songs [load] fetches, from [index]; [shuffle] sets the shuffle
/// mode first. Reports failures like [guarded]. Every play button goes
/// through here.
Future<void> playFrom(BuildContext context, SongsLoader load, {bool? shuffle, int? index}) {
  final player = context.read<PlayerController>();
  return guarded(context, () async => player.playSongs(await load(), shuffle: shuffle, index: index));
}

/// Plays [songs] from [index], as a tap on a song row does.
Future<void> playList(BuildContext context, List<Song> songs, int index) =>
    playFrom(context, () async => songs, index: index);
