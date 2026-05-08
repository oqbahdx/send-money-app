import '../../../../core/error/result.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/auth_repository.dart';

class CheckAuthUseCase implements UseCase<bool, NoParams> {
  CheckAuthUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<Result<bool>> call(NoParams params) {
    return _repository.hasValidSession();
  }
}
