import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/app_exceptions.dart';
import '../../../../core/error/error_mapper.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/utils/auth_token_store.dart';
import '../models/send_money_receipt_model.dart';
import '../models/transaction_page_model.dart';

abstract class TransactionRemoteDataSource {
  Future<SendMoneyReceiptModel> sendMoney({
    required String recipient,
    required double amount,
    String? note,
  });

  Future<TransactionPageModel> getHistory({
    required int page,
    required int pageSize,
  });
}

class TransactionRemoteDataSourceImpl implements TransactionRemoteDataSource {
  TransactionRemoteDataSourceImpl(this._apiClient, this._tokenStore);

  final ApiClient _apiClient;
  final AuthTokenStore _tokenStore;

  @override
  Future<SendMoneyReceiptModel> sendMoney({
    required String recipient,
    required double amount,
    String? note,
  }) async {
    try {
      final response = await _apiClient.dio.post<dynamic>(
        ApiConstants.sendMoney,
        data: <String, dynamic>{
          'receiverPhoneNumber': recipient,
          'amount': amount,
          'note': note,
        },
      );

      final body = _extractBody(response.data);
      return SendMoneyReceiptModel.fromJson(body);
    } on DioException catch (e) {
      throw ErrorMapper.mapDioException(e);
    }
  }

  @override
  Future<TransactionPageModel> getHistory({
    required int page,
    required int pageSize,
  }) async {
    try {
      final currentUserId = await _tokenStore.getUserId();

      final response = await _apiClient.dio.get<dynamic>(
        ApiConstants.transactions,
        queryParameters: <String, dynamic>{'page': page, 'pageSize': pageSize},
      );

      final body = _extractBody(response.data);
      return TransactionPageModel.fromJson(<String, dynamic>{
        ...body,
        if (!body.containsKey('page')) 'page': page,
        if (!body.containsKey('pageSize')) 'pageSize': pageSize,
      }, currentUserId: currentUserId);
    } on DioException catch (e) {
      throw ErrorMapper.mapDioException(e);
    }
  }

  Map<String, dynamic> _extractBody(dynamic body) {
    if (body is Map<String, dynamic>) {
      final data = body['data'];
      if (data is Map<String, dynamic>) {
        return data;
      }
      if (data is List && data.isNotEmpty) {
        return {'transactions': data, 'items': data};
      }
      return body;
    }

    if (body is List && body.isNotEmpty) {
      return {'transactions': body, 'items': body};
    }

    throw const ServerException('Invalid transactions response');
  }
}
