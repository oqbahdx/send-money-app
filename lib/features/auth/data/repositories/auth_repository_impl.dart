import '../../../../core/error/error_mapper.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/auth_session_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_data_source.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required AuthLocalDataSource localDataSource,
  }) : _remoteDataSource = remoteDataSource,
       _localDataSource = localDataSource;

  final AuthRemoteDataSource _remoteDataSource;
  final AuthLocalDataSource _localDataSource;

  @override
  Future<Result<AuthSessionEntity>> login({
    required String phoneNumber,
    required String password,
  }) async {
    try {
      final session = await _remoteDataSource.login(
        phoneNumber: phoneNumber,
        password: password,
      );

      await _localDataSource.saveSessionTokens(
        accessToken: session.token,
        refreshToken: session.refreshToken,
      );
      await _localDataSource.savePhoneNumber(phoneNumber);
      await _localDataSource.saveUserId(session.user.id);
      return Result.success(session);
    } catch (e) {
      return Result.error(ErrorMapper.mapExceptionToFailure(e));
    }
  }

  @override
  Future<Result<AuthSessionEntity>> register({
    required String fullName,
    required String phoneNumber,
    required String email,
    required String password,
  }) async {
    try {
      final session = await _remoteDataSource.register(
        fullName: fullName,
        phoneNumber: phoneNumber,
        email: email,
        password: password,
      );
      return Result.success(session);
    } catch (e) {
      return Result.error(ErrorMapper.mapExceptionToFailure(e));
    }
  }

  @override
  Future<Result<bool>> hasValidSession() async {
    try {
      final hasValidAccessToken = await _localDataSource.hasValidAccessToken();
      if (hasValidAccessToken) {
        return Result.success(true);
      }

      final refreshResult = await refreshSession();
      return Result.success(refreshResult.data == true);
    } catch (e) {
      return Result.error(ErrorMapper.mapExceptionToFailure(e));
    }
  }

  @override
  Future<Result<bool>> refreshSession() async {
    try {
      final hasRefreshToken = await _localDataSource.hasRefreshToken();
      if (!hasRefreshToken) {
        return Result.success(false);
      }

      final refreshToken = await _localDataSource.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        return Result.success(false);
      }

      final refreshed = await _remoteDataSource.refreshToken(
        refreshToken: refreshToken,
      );

      await _localDataSource.saveSessionTokens(
        accessToken: refreshed.token,
        refreshToken: refreshed.refreshToken.isEmpty
            ? refreshToken
            : refreshed.refreshToken,
      );

      return Result.success(true);
    } catch (e) {
      await _localDataSource.clearTokens();
      return Result.error(ErrorMapper.mapExceptionToFailure(e));
    }
  }

  @override
  Future<void> logout() {
    return _localDataSource.clearTokens();
  }
}
