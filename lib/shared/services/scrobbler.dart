import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:jewelcase/shared/api/subsonic_client.dart';
import 'package:jewelcase/shared/models/song.dart';
import 'package:jewelcase/shared/utils/playback_rules.dart';

/// Reports plays to the server: "now playing" when a play starts, then a
/// submission once it passes [scrobbleThreshold]. The player tells it when a
/// new play starts and where playback is.
class Scrobbler {
  Scrobbler(this._client);

  final SubsonicClient? Function() _client;
  Song? _song;
  bool _submitted = false;

  /// A new play of [song] started (a new song, or a repeat-one loop).
  void startPlay(Song? song) {
    _song = song;
    _submitted = false;
    if (song != null) _send(song, submission: false);
  }

  /// Playback reached [position] of a track lasting [duration].
  void onPosition(Duration position, Duration duration) {
    final song = _song;
    if (song == null || _submitted) return;
    final threshold = scrobbleThreshold(duration);
    if (threshold == null || position < threshold) return;
    _submitted = true;
    _send(song, submission: true);
  }

  void _send(Song song, {required bool submission}) {
    final client = _client();
    if (client == null) return;
    unawaited(
      client.scrobble(song.id, submission: submission).catchError((Object e) => debugPrint('Scrobble failed: $e')),
    );
  }
}
