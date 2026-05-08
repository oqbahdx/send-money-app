import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

import '../constants/storage_keys.dart';

class AuthTokenStore {
  AuthTokenStore(this._secureStorage);

  final FlutterSecureStorage _secureStorage;

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _secureStorage.write(key: StorageKeys.jwtToken, value: accessToken);
    await _secureStorage.write(
      key: StorageKeys.refreshToken,
      value: refreshToken,
    );
  }

  Future<void> saveToken(String token) async {
    await _secureStorage.write(key: StorageKeys.jwtToken, value: token);
  }

  Future<void> saveRefreshToken(String token) async {
    await _secureStorage.write(key: StorageKeys.refreshToken, value: token);
  }

  Future<String?> getAccessToken() async {
    return _secureStorage.read(key: StorageKeys.jwtToken);
  }

  Future<String?> getToken() async {
    return getAccessToken();
  }

  Future<String?> getRefreshToken() async {
    return _secureStorage.read(key: StorageKeys.refreshToken);
  }

  Future<void> savePhoneNumber(String phoneNumber) async {
    await _secureStorage.write(
      key: StorageKeys.phoneNumber,
      value: phoneNumber,
    );
  }

  Future<String?> getPhoneNumber() async {
    return _secureStorage.read(key: StorageKeys.phoneNumber);
  }

  Future<void> saveUserId(String userId) async {
    await _secureStorage.write(key: 'user_id', value: userId);
  }

  Future<String?> getUserId() async {
    return _secureStorage.read(key: 'user_id');
  }

  Future<void> clearToken() async {
    await _secureStorage.delete(key: StorageKeys.jwtToken);
  }

  Future<void> clearTokens() async {
    await _secureStorage.delete(key: StorageKeys.jwtToken);
    await _secureStorage.delete(key: StorageKeys.refreshToken);
    await _secureStorage.delete(key: StorageKeys.phoneNumber);
    await _secureStorage.delete(key: 'user_id');
  }

  Future<bool> hasValidToken() async {
    final token = await getAccessToken();
    if (token == null || token.isEmpty) {
      return false;
    }

    return !_isJwtExpired(token);
  }

  Future<bool> hasRefreshToken() async {
    final token = await getRefreshToken();
    return token != null && token.isNotEmpty;
  }

  bool _isJwtExpired(String token) {
    try {
      return JwtDecoder.isExpired(token);
    } catch (_) {
      return false;
    }
  }
}
