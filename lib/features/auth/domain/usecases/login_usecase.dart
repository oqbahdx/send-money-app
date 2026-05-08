import '../../../../core/error/result.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/auth_session_entity.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase implements UseCase<AuthSessionEntity, LoginParams> {
  LoginUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<Result<AuthSessionEntity>> call(LoginParams params) {
    return _repository.login(
      phoneNumber: params.phoneNumber,
      password: params.password,
    );
  }
}

class LoginParams {
  const LoginParams({required this.phoneNumber, required this.password});

  final String phoneNumber;
  final String password;
}
