import '../../../../core/error/error_mapper.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/notification_entity.dart';
import '../../domain/repositories/notification_repository.dart';
import '../datasources/notification_remote_data_source.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  NotificationRepositoryImpl(this._remoteDataSource);

  final NotificationRemoteDataSource _remoteDataSource;

  @override
  Future<Result<List<NotificationEntity>>> getNotifications() async {
    try {
      final items = await _remoteDataSource.getNotifications();
      return Result.success(items);
    } catch (e) {
      return Result.error(ErrorMapper.mapExceptionToFailure(e));
    }
  }
}
