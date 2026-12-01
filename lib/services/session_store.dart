import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../blocs/auth_state.dart';

/// Bonus: "remember me". The signed-in user is kept in encrypted storage
/// (Keychain on iOS, Android KeyStore), not in plain SharedPreferences.
class SessionStore {
  static const _key = 'auth_session';

  final FlutterSecureStorage _storage;

  const SessionStore([this._storage = const FlutterSecureStorage()]);

  /// Best effort: if storage fails the user just logs in again next time.
  Future<void> save(AuthSuccess user) => _storage
      .write(
        key: _key,
        value: jsonEncode({'username': user.username, 'email': user.email}),
      )
      .catchError((Object _) {});

  /// The saved user, or null. Broken or unreadable data means "logged out".
  Future<AuthSuccess?> read() async {
    try {
      final raw = await _storage.read(key: _key);
      if (raw == null) return null;
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return AuthSuccess(json['username'] as String, json['email'] as String);
    } catch (_) {
      // Runs before runApp(): any failure (KeyStore reset after a restore,
      // browser crypto unavailable, bad JSON) must mean "logged out", never
      // a crash on cold start.
      return null;
    }
  }

  Future<void> clear() => _storage.delete(key: _key).catchError((Object _) {});
}
