import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/app_exceptions.dart';
import '../../../../core/error/error_mapper.dart';
import '../../../../core/network/api_client.dart';
import '../models/auth_session_model.dart';

abstract class AuthRemoteDataSource {
  Future<AuthSessionModel> login({
    required String phoneNumber,
    required String password,
  });

  Future<AuthSessionModel> register({
    required String fullName,
    required String phoneNumber,
    required String email,
    required String password,
  });

  Future<AuthSessionModel> refreshToken({required String refreshToken});
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<AuthSessionModel> login({
    required String phoneNumber,
    required String password,
  }) async {
    try {
      final response = await _apiClient.dio.post<dynamic>(
        ApiConstants.login,
        data: <String, dynamic>{
          'phoneNumber': phoneNumber,
          'password': password,
        },
      );

      return AuthSessionModel.fromJson(_extractData(response.data));
    } on DioException catch (e) {
      throw ErrorMapper.mapDioException(e);
    }
  }

  @override
  Future<AuthSessionModel> register({
    required String fullName,
    required String phoneNumber,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _apiClient.dio.post<dynamic>(
        ApiConstants.register,
        data: <String, dynamic>{
          'fullName': fullName,
          'phoneNumber': phoneNumber,
          'email': email,
          'password': password,
        },
      );

      return AuthSessionModel.fromJson(_extractData(response.data));
    } on DioException catch (e) {
      throw ErrorMapper.mapDioException(e);
    }
  }

  @override
  Future<AuthSessionModel> refreshToken({required String refreshToken}) async {
    try {
      final response = await _apiClient.dio.post<dynamic>(
        ApiConstants.refreshToken,
        data: <String, dynamic>{'refreshToken': refreshToken},
      );

      return AuthSessionModel.fromJson(_extractData(response.data));
    } on DioException catch (e) {
      throw ErrorMapper.mapDioException(e);
    }
  }

  Map<String, dynamic> _extractData(dynamic body) {
    if (body is Map<String, dynamic>) {
      final nestedData = body['data'];
      if (nestedData is Map<String, dynamic>) {
        return nestedData;
      }

      return body;
    }

    throw const ServerException('Invalid server response');
  }
}
