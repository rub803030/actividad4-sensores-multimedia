import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class AccessTokenStore {
  Future<String?> readToken();

  Future<void> writeToken(String token);

  Future<void> clearToken();
}

class SecureAccessTokenStore implements AccessTokenStore {
  SecureAccessTokenStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const String _tokenKey = 'access_token';

  final FlutterSecureStorage _storage;

  @override
  Future<String?> readToken() async {
    final token = await _storage.read(key: _tokenKey);
    final normalizedToken = token?.trim();
    if (normalizedToken == null || normalizedToken.isEmpty) return null;
    return normalizedToken;
  }

  @override
  Future<void> writeToken(String token) {
    final normalizedToken = token.trim();
    if (normalizedToken.isEmpty) {
      throw ArgumentError.value(token, 'token', 'Must not be empty.');
    }
    return _storage.write(key: _tokenKey, value: normalizedToken);
  }

  @override
  Future<void> clearToken() => _storage.delete(key: _tokenKey);
}
