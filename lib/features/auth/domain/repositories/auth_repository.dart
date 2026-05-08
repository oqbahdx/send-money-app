import '../../../../core/error/result.dart';
import '../entities/auth_session_entity.dart';

abstract class AuthRepository {
  Future<Result<AuthSessionEntity>> login({
    required String phoneNumber,
    required String password,
  });

  Future<Result<AuthSessionEntity>> register({
    required String fullName,
    required String phoneNumber,
    required String email,
    required String password,
  });

  Future<Result<bool>> hasValidSession();

  Future<Result<bool>> refreshSession();

  Future<void> logout();
}
