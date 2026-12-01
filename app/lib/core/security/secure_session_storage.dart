import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Keeps the Supabase session (access + refresh token) in the platform
/// keystore (Android Keystore-backed encryption) instead of plain
/// SharedPreferences, so a backup or a rooted-device file grab does not hand
/// over a live login.
class SecureSessionStorage extends LocalStorage {
  const SecureSessionStorage();

  static const String _key = 'hema.supabase.session';
  static const FlutterSecureStorage _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(),
  );

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> hasAccessToken() => _storage.containsKey(key: _key);

  @override
  Future<String?> accessToken() => _storage.read(key: _key);

  @override
  Future<void> removePersistedSession() => _storage.delete(key: _key);

  @override
  Future<void> persistSession(String persistSessionString) =>
      _storage.write(key: _key, value: persistSessionString);
}

/// Small encrypted key-value store for app settings that are security-relevant
/// (e.g. whether app lock is on), so they cannot be flipped by editing prefs.
class SecurePrefs {
  const SecurePrefs();
  static const FlutterSecureStorage _storage = FlutterSecureStorage(aOptions: AndroidOptions());

  Future<bool> getBool(String key) async => (await _storage.read(key: 'hema.pref.$key')) == '1';
  Future<void> setBool(String key, bool value) => _storage.write(key: 'hema.pref.$key', value: value ? '1' : '0');
}
