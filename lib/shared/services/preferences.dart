import 'package:shared_preferences/shared_preferences.dart';

/// The app's saved settings. Every key lives here, so nothing else touches
/// shared_preferences. Loaded once at startup ([load]), so reads are
/// synchronous. Credentials are not settings: they go to the secure storage
/// (see `SessionController`).
class Preferences {
  Preferences._(this._store);

  static const _libraryId = 'jewelcase.libraryId';
  static const _albumSort = 'jewelcase.albumSort';

  static Future<Preferences> load() async => Preferences._(
    await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(allowList: {_libraryId, _albumSort}),
    ),
  );

  final SharedPreferencesWithCache _store;

  /// The selected library; `null` means all libraries.
  String? get libraryId => _store.getString(_libraryId);
  Future<void> setLibraryId(String? id) => _write(_libraryId, id);

  /// The Albums screen's sort, as its API value.
  String? get albumSort => _store.getString(_albumSort);
  Future<void> setAlbumSort(String value) => _write(_albumSort, value);

  Future<void> _write(String key, String? value) => value == null ? _store.remove(key) : _store.setString(key, value);
}
