import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../constants/storage_keys.dart';

class TokenStorageService {
  TokenStorageService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  Future<void> saveSession({
    required String accessToken,
    required String tokenType,
    required int expiresIn,
    required String email,
  }) async {
    await Future.wait([
      _storage.write(key: StorageKeys.accessToken, value: accessToken),
      _storage.write(key: StorageKeys.tokenType, value: tokenType),
      _storage.write(key: StorageKeys.expiresIn, value: expiresIn.toString()),
      _storage.write(key: StorageKeys.userEmail, value: email),
    ]);
  }

  Future<String?> getAccessToken() {
    return _storage.read(key: StorageKeys.accessToken);
  }

  Future<String?> getTokenType() {
    return _storage.read(key: StorageKeys.tokenType);
  }

  Future<int?> getExpiresIn() async {
    final raw = await _storage.read(key: StorageKeys.expiresIn);
    if (raw == null) return null;
    return int.tryParse(raw);
  }

  Future<String?> getUserEmail() {
    return _storage.read(key: StorageKeys.userEmail);
  }

  Future<void> clearSession() async {
    await Future.wait([
      _storage.delete(key: StorageKeys.accessToken),
      _storage.delete(key: StorageKeys.tokenType),
      _storage.delete(key: StorageKeys.expiresIn),
      _storage.delete(key: StorageKeys.userEmail),
    ]);
  }
}
