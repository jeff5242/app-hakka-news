import 'package:dio/dio.dart';

import 'interceptors/error_interceptor.dart';
import 'interceptors/retry_interceptor.dart';

/// Base Dio factory — shared configuration for all API clients.
Dio createBaseDio({
  required String baseUrl,
  Duration connectTimeout = const Duration(seconds: 15),
  Duration receiveTimeout = const Duration(seconds: 15),
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: connectTimeout,
      receiveTimeout: receiveTimeout,
      headers: {
        'Accept': 'application/json',
      },
    ),
  );

  dio.interceptors.addAll([
    RetryInterceptor(dio: dio),
    ErrorInterceptor(),
  ]);

  return dio;
}
