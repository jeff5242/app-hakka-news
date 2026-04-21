import 'dart:io';

import 'package:dio/dio.dart';

import '../../exceptions/app_exceptions.dart';

/// Converts Dio errors into typed [AppException]s.
class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final exception = _mapToAppException(err);
    handler.reject(
      DioException(
        requestOptions: err.requestOptions,
        response: err.response,
        type: err.type,
        error: exception,
      ),
    );
  }

  AppException _mapToAppException(DioException err) {
    // Network / connection errors
    if (err.type == DioExceptionType.connectionError ||
        err.type == DioExceptionType.connectionTimeout ||
        err.error is SocketException) {
      return const NetworkException();
    }

    // Timeout errors
    if (err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.receiveTimeout) {
      return const TimeoutException();
    }

    // HTTP status code errors
    final statusCode = err.response?.statusCode;
    if (statusCode != null) {
      return switch (statusCode) {
        401 || 403 => const AuthException(),
        404 => const NotFoundException(),
        409 => const ConflictException(),
        422 => const ValidationException(),
        >= 500 => ServerException(
            statusCode: statusCode,
            debugInfo: err.response?.data?.toString(),
          ),
        _ => UnknownException(
            debugInfo: 'HTTP $statusCode: ${err.message}',
          ),
      };
    }

    return UnknownException(debugInfo: err.message);
  }
}
