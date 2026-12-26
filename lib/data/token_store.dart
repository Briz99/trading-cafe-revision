import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Keeps the GitHub read-only token.
abstract interface class TokenStore {
  Future<String?> read();

  Future<void> write(String token);

  Future<void> clear();
}

/// Encrypted with a key held by Android's keystore. The token is never part
/// of the app's backup file.
class SecureTokenStore implements TokenStore {
  new({this._storage = const FlutterSecureStorage()});

  static const _key = 'github_token';

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read() async {
    try {
      return await _storage.read(key: _key);
    } on PlatformException {
      // The keystore key is lost (phone restored): ask for the token again.
      return null;
    }
  }

  @override
  Future<void> write(String token) => _storage.write(key: _key, value: token);

  @override
  Future<void> clear() => _storage.delete(key: _key);
}

/// Volatile storage, for tests.
class InMemoryTokenStore implements TokenStore {
  new([this.token]);

  String? token;

  @override
  Future<String?> read() async => token;

  @override
  Future<void> write(String token) async => this.token = token;

  @override
  Future<void> clear() async => token = null;
}
