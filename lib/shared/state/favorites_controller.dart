import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:jewelcase/shared/api/subsonic_client.dart';
import 'package:jewelcase/shared/models/favorite_kind.dart';
import 'package:jewelcase/shared/models/search_results.dart';

/// Single source of truth for what is starred (across all libraries), so every
/// star icon in the app stays in sync. Toggles are optimistic and roll back
/// on failure.
class FavoritesController extends ChangeNotifier {
  SubsonicClient? _client;
  final _ids = <String>{};

  void attach(SubsonicClient? client) {
    if (identical(client, _client)) return;
    _client = client;
    _ids.clear();
    notifyListeners();
    if (client != null) {
      unawaited(
        refresh().catchError((Object e) {
          debugPrint('Could not load favorites: $e');
          return const SearchResults();
        }),
      );
    }
  }

  bool isFavorite(String id) => _ids.contains(id);

  Future<SearchResults> refresh() async {
    final client = _client;
    if (client == null) return const SearchResults();
    final starred = await client.getStarred();
    _ids
      ..clear()
      ..addAll(starred.songs.map((s) => s.id))
      ..addAll(starred.albums.map((a) => a.id))
      ..addAll(starred.artists.map((a) => a.id));
    notifyListeners();
    return starred;
  }

  Future<void> toggle(String id, FavoriteKind kind) async {
    final client = _client;
    if (client == null) return;
    final wasFavorite = _ids.contains(id);
    wasFavorite ? _ids.remove(id) : _ids.add(id);
    notifyListeners();
    final change = wasFavorite ? client.unstar : client.star;
    try {
      await switch (kind) {
        FavoriteKind.song => change(songId: id),
        FavoriteKind.album => change(albumId: id),
        FavoriteKind.artist => change(artistId: id),
      };
    } catch (e) {
      wasFavorite ? _ids.add(id) : _ids.remove(id);
      notifyListeners();
      rethrow;
    }
  }
}
