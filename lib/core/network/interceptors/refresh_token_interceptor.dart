import 'dart:async';

import 'package:dio/dio.dart';

import '../../constants/api_constants.dart';
import '../../constants/route_names.dart';
import '../../utils/app_navigator.dart';
import '../../utils/auth_token_store.dart';

class RefreshTokenInterceptor extends QueuedInterceptor {
  RefreshTokenInterceptor({
    required Dio dio,
    required AuthTokenStore tokenStore,
    required AppNavigator appNavigator,
  }) : _dio = dio,
       _tokenStore = tokenStore,
       _appNavigator = appNavigator;

  final Dio _dio;
  final AuthTokenStore _tokenStore;
  final AppNavigator _appNavigator;

  bool _isRefreshing = false;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final requestOptions = err.requestOptions;

    final isUnauthorized = err.response?.statusCode == 401;
    final hasRetried = requestOptions.extra['retried'] == true;

    if (!isUnauthorized || hasRetried || _isExcludedPath(requestOptions.path)) {
      return handler.next(err);
    }

    final hasRefreshToken = await _tokenStore.hasRefreshToken();
    if (!hasRefreshToken) {
      await _forceLogout();
      return handler.next(err);
    }

    try {
      if (_isRefreshing) {
        await _waitUntilRefreshEnds();
      } else {
        _isRefreshing = true;
        await _refreshAccessToken();
        _isRefreshing = false;
      }

      final newAccessToken = await _tokenStore.getAccessToken();
      if (newAccessToken == null || newAccessToken.isEmpty) {
        throw DioException(
          requestOptions: requestOptions,
          message: 'No access token available after refresh',
        );
      }

      final retryRequest = requestOptions.copyWith(
        headers: <String, dynamic>{
          ...requestOptions.headers,
          'Authorization': 'Bearer $newAccessToken',
        },
        extra: <String, dynamic>{...requestOptions.extra, 'retried': true},
      );

      final response = await _dio.fetch<dynamic>(retryRequest);
      return handler.resolve(response);
    } catch (_) {
      _isRefreshing = false;
      await _forceLogout();
      return handler.next(err);
    }
  }

  bool _isExcludedPath(String path) {
    return path.contains(ApiConstants.login) ||
        path.contains(ApiConstants.register) ||
        path.contains(ApiConstants.refreshToken);
  }

  Future<void> _refreshAccessToken() async {
    final refreshToken = await _tokenStore.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      throw DioException(
        requestOptions: RequestOptions(path: ApiConstants.refreshToken),
        message: 'Missing refresh token',
      );
    }

    final refreshDio = Dio(_dio.options.copyWith());
    final response = await refreshDio.post<dynamic>(
      ApiConstants.refreshToken,
      data: <String, dynamic>{'refreshToken': refreshToken},
      options: Options(headers: <String, dynamic>{'Authorization': null}),
    );

    final body = response.data;
    if (body is! Map<String, dynamic>) {
      throw DioException(
        requestOptions: response.requestOptions,
        message: 'Invalid refresh token response format',
      );
    }

    final data = body['data'] is Map<String, dynamic>
        ? body['data'] as Map<String, dynamic>
        : body;

    final accessToken = (data['token'] ?? data['accessToken'] ?? '')
        .toString()
        .trim();
    final newRefreshToken = (data['refreshToken'] ?? refreshToken)
        .toString()
        .trim();

    if (accessToken.isEmpty) {
      throw DioException(
        requestOptions: response.requestOptions,
        message: 'Refresh token response missing access token',
      );
    }

    await _tokenStore.saveTokens(
      accessToken: accessToken,
      refreshToken: newRefreshToken,
    );
  }

  Future<void> _waitUntilRefreshEnds() async {
    while (_isRefreshing) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
  }

  Future<void> _forceLogout() async {
    await _tokenStore.clearTokens();
    _appNavigator.pushNamedAndClear(RouteNames.login);
  }
}
