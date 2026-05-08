import 'package:dio/dio.dart';

import 'app_exceptions.dart';
import 'failures.dart';

class ErrorMapper {
  ErrorMapper._();

  static AppException mapDioException(DioException exception) {
    switch (exception.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return const NetworkException('Network error. Please try again.');
      case DioExceptionType.badResponse:
        final statusCode = exception.response?.statusCode;
        final serverMessage = exception.response?.data is Map<String, dynamic>
            ? (exception.response?.data['message'] as String?)
            : null;

        if (statusCode == 401) {
          return UnauthorizedException(
            serverMessage ?? 'Your session has expired. Please login again.',
          );
        }

        if (statusCode == 400 || statusCode == 422) {
          return ValidationException(
            serverMessage ?? 'Some input values are invalid.',
            code: statusCode,
          );
        }

        return ServerException(
          serverMessage ?? 'Server error occurred. Please try later.',
          code: statusCode,
        );
      case DioExceptionType.cancel:
        return const AppException('Request was cancelled.');
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return const AppException('Unexpected error occurred.');
    }
  }

  static Failure mapExceptionToFailure(Object error) {
    if (error is NetworkException) {
      return NetworkFailure(error.message);
    }

    if (error is UnauthorizedException) {
      return UnauthorizedFailure(error.message);
    }

    if (error is ValidationException) {
      return ValidationFailure(error.message);
    }

    if (error is ServerException) {
      return ServerFailure(error.message);
    }

    if (error is AppException) {
      return UnknownFailure(error.message);
    }

    return const UnknownFailure('Something went wrong.');
  }
}
