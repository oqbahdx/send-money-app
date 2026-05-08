import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/app_exceptions.dart';
import '../../../../core/error/error_mapper.dart';
import '../../../../core/network/api_client.dart';
import '../models/wallet_balance_model.dart';

abstract class WalletRemoteDataSource {
  Future<WalletBalanceModel> getBalance();
}

class WalletRemoteDataSourceImpl implements WalletRemoteDataSource {
  WalletRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<WalletBalanceModel> getBalance() async {
    try {
      final response = await _apiClient.dio.get<dynamic>(ApiConstants.balance);
      final body = response.data;

      if (body is Map<String, dynamic>) {
        final data = body['data'];
        if (data is Map<String, dynamic>) {
          return WalletBalanceModel.fromJson(data);
        }

        return WalletBalanceModel.fromJson(body);
      }

      throw const ServerException('Invalid balance response');
    } on DioException catch (e) {
      throw ErrorMapper.mapDioException(e);
    }
  }
}
