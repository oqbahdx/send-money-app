import '../../../../core/error/result.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/auth_session_entity.dart';
import '../repositories/auth_repository.dart';

class RegisterUseCase implements UseCase<AuthSessionEntity, RegisterParams> {
  RegisterUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<Result<AuthSessionEntity>> call(RegisterParams params) {
    return _repository.register(
      fullName: params.fullName,
      phoneNumber: params.phoneNumber,
      email: params.email,
      password: params.password,
    );
  }
}

class RegisterParams {
  const RegisterParams({
    required this.fullName,
    required this.phoneNumber,
    required this.email,
    required this.password,
  });

  final String fullName;
  final String phoneNumber;
  final String email;
  final String password;
}
