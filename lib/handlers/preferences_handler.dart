import 'package:shared_preferences/shared_preferences.dart';

/// Plain key-value storage for non-secret settings.
class PreferencesHandler {
  const PreferencesHandler();

  Future<bool?> readBool(String key) async => (await _store()).getBool(key);

  Future<int?> readInt(String key) async => (await _store()).getInt(key);

  Future<String?> readString(String key) async =>
      (await _store()).getString(key);

  Future<void> writeBool(String key, {required bool value}) async =>
      _ensureSaved(await (await _store()).setBool(key, value), key);

  Future<void> writeInt(String key, int value) async =>
      _ensureSaved(await (await _store()).setInt(key, value), key);

  Future<void> writeString(String key, String value) async =>
      _ensureSaved(await (await _store()).setString(key, value), key);

  Future<void> remove(String key) async =>
      _ensureSaved(await (await _store()).remove(key), key);

  Future<SharedPreferences> _store() => SharedPreferences.getInstance();

  void _ensureSaved(bool isSaved, String key) {
    if (!isSaved) throw StateError('Could not save preference "$key"');
  }
}
