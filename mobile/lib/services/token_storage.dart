import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// Stores the JWT in the platform's secure storage (Android Keystore-backed)
// rather than plain SharedPreferences, since this is a credential, not a
// UI preference like theme mode.
class TokenStorage {
  static const _storage = FlutterSecureStorage();
  static const _tokenKey = 'auth_token';

  static Future<void> saveToken(String token) =>
      _storage.write(key: _tokenKey, value: token);

  static Future<String?> getToken() => _storage.read(key: _tokenKey);

  static Future<void> clearToken() => _storage.delete(key: _tokenKey);
}
