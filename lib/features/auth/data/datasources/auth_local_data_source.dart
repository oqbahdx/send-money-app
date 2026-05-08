import '../../../../core/utils/auth_token_store.dart';

abstract class AuthLocalDataSource {
  Future<void> saveSessionTokens({
    required String accessToken,
    String? refreshToken,
  });

  Future<void> savePhoneNumber(String phoneNumber);

  Future<String?> getPhoneNumber();

  Future<void> saveUserId(String userId);

  Future<String?> getUserId();

  Future<bool> hasValidAccessToken();

  Future<bool> hasRefreshToken();

  Future<String?> getRefreshToken();

  Future<void> clearTokens();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  AuthLocalDataSourceImpl(this._tokenStore);

  final AuthTokenStore _tokenStore;

  @override
  Future<void> saveSessionTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    await _tokenStore.saveToken(accessToken);

    if (refreshToken != null && refreshToken.isNotEmpty) {
      await _tokenStore.saveRefreshToken(refreshToken);
    }
  }

  @override
  Future<void> savePhoneNumber(String phoneNumber) async {
    await _tokenStore.savePhoneNumber(phoneNumber);
  }

  @override
  Future<String?> getPhoneNumber() async {
    return _tokenStore.getPhoneNumber();
  }

  @override
  Future<void> saveUserId(String userId) async {
    await _tokenStore.saveUserId(userId);
  }

  @override
  Future<String?> getUserId() async {
    return _tokenStore.getUserId();
  }

  @override
  Future<bool> hasValidAccessToken() {
    return _tokenStore.hasValidToken();
  }

  @override
  Future<bool> hasRefreshToken() {
    return _tokenStore.hasRefreshToken();
  }

  @override
  Future<String?> getRefreshToken() {
    return _tokenStore.getRefreshToken();
  }

  @override
  Future<void> clearTokens() {
    return _tokenStore.clearTokens();
  }
}
