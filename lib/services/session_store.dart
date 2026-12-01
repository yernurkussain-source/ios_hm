import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../blocs/auth_state.dart';

/// Bonus: "remember me". The signed-in user is kept in encrypted storage
/// (Keychain on iOS, Android KeyStore), not in plain SharedPreferences.
class SessionStore {
  static const _key = 'auth_session';

  final FlutterSecureStorage _storage;

  const SessionStore([this._storage = const FlutterSecureStorage()]);

  Future<void> save(AuthSuccess user) => _storage.write(
    key: _key,
    value: jsonEncode({'username': user.username, 'email': user.email}),
  );

  /// The saved user, or null. Broken or unreadable data means "logged out".
  Future<AuthSuccess?> read() async {
    try {
      final raw = await _storage.read(key: _key);
      if (raw == null) return null;
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return AuthSuccess(json['username'] as String, json['email'] as String);
    } on PlatformException {
      return null; // e.g. KeyStore reset after a device restore
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  Future<void> clear() => _storage.delete(key: _key);
}
