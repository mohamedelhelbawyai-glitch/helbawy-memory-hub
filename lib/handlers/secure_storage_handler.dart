import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Keychain / Keystore storage for secrets. Errors reach the caller.
class SecureStorageHandler {
  const SecureStorageHandler();

  static const _storage = FlutterSecureStorage(
    // The default wipes unreadable data, which would silently remove the lock.
    aOptions: AndroidOptions(resetOnError: false),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  Future<String?> read(String key) => _storage.read(key: key);

  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  Future<void> delete(String key) => _storage.delete(key: key);

  Future<void> deleteAll() => _storage.deleteAll();
}
