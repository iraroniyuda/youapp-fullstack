import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthStore {
  AuthStore._();
  static final AuthStore instance = AuthStore._();
  static const _kToken = 'auth_token';
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<String?> get token async => _storage.read(key: _kToken);
  Future<void> setToken(String token) => _storage.write(key: _kToken, value: token);
  Future<void> clear() => _storage.delete(key: _kToken);
}
