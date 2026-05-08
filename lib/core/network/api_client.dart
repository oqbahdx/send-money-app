import 'package:dio/dio.dart';
import 'package:dio_smart_retry/dio_smart_retry.dart';
import 'package:flutter/foundation.dart';

import '../constants/api_constants.dart';
import '../utils/app_navigator.dart';
import '../utils/auth_token_store.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/refresh_token_interceptor.dart';

class ApiClient {
  ApiClient({
    required AuthTokenStore tokenStore,
    required AppNavigator appNavigator,
  }) : dio = Dio(
         BaseOptions(
           baseUrl: ApiConstants.baseUrl,
           connectTimeout: ApiConstants.connectTimeout,
           sendTimeout: ApiConstants.sendTimeout,
           receiveTimeout: ApiConstants.receiveTimeout,
           headers: <String, dynamic>{
             Headers.contentTypeHeader: Headers.jsonContentType,
             Headers.acceptHeader: '*/*',
           },
         ),
       ) {
    dio.interceptors.add(AuthInterceptor(tokenStore));
    dio.interceptors.add(
      RefreshTokenInterceptor(
        dio: dio,
        tokenStore: tokenStore,
        appNavigator: appNavigator,
      ),
    );

    dio.interceptors.add(
      RetryInterceptor(
        dio: dio,
        retries: 2,
        retryDelays: const [Duration(milliseconds: 500), Duration(seconds: 1)],
      ),
    );

    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(
          requestBody: true,
          responseBody: true,
          requestHeader: false,
          responseHeader: false,
        ),
      );
    }
  }

  final Dio dio;
}
