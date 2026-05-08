import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/error_mapper.dart';
import '../../../../core/network/api_client.dart';
import '../models/notification_model.dart';

abstract class NotificationRemoteDataSource {
  Future<List<NotificationModel>> getNotifications();
}

class NotificationRemoteDataSourceImpl implements NotificationRemoteDataSource {
  NotificationRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<NotificationModel>> getNotifications() async {
    try {
      final response = await _apiClient.dio.get<dynamic>(
        ApiConstants.notifications,
      );
      final body = response.data;

      if (body is Map<String, dynamic>) {
        final dynamic listData =
            body['data'] ?? body['items'] ?? body['notifications'];

        if (listData is List) {
          return listData
              .whereType<Map<String, dynamic>>()
              .map(NotificationModel.fromJson)
              .toList();
        }
      }

      if (body is List) {
        return body
            .whereType<Map<String, dynamic>>()
            .map(NotificationModel.fromJson)
            .toList();
      }

      return <NotificationModel>[];
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return <NotificationModel>[];
      }
      throw ErrorMapper.mapDioException(e);
    }
  }
}
