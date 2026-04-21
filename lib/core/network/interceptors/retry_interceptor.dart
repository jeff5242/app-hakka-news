import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Retries failed requests on 5xx or timeout errors (max 2 retries).
class RetryInterceptor extends Interceptor {
  RetryInterceptor({
    required this.dio,
    this.maxRetries = 2,
    this.retryDelay = const Duration(seconds: 1),
  });

  final Dio dio;
  final int maxRetries;
  final Duration retryDelay;

  static const _retryCountKey = 'retry_count';

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final retryCount =
        (err.requestOptions.extra[_retryCountKey] as int?) ?? 0;

    if (!_shouldRetry(err) || retryCount >= maxRetries) {
      return handler.next(err);
    }

    debugPrint(
      '[RetryInterceptor] Retry ${retryCount + 1}/$maxRetries: '
      '${err.requestOptions.path}',
    );

    await Future<void>.delayed(retryDelay * (retryCount + 1));

    err.requestOptions.extra[_retryCountKey] = retryCount + 1;

    try {
      final response = await dio.fetch<dynamic>(err.requestOptions);
      return handler.resolve(response);
    } on DioException catch (retryErr) {
      return handler.next(retryErr);
    }
  }

  bool _shouldRetry(DioException err) {
    // Only retry on server errors or timeout
    if (err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.connectionTimeout) {
      return true;
    }

    final statusCode = err.response?.statusCode;
    if (statusCode != null && statusCode >= 500) {
      return true;
    }

    return false;
  }
}
