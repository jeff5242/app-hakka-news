import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hakka_news/core/exceptions/app_exceptions.dart';
import 'package:hakka_news/core/network/interceptors/error_interceptor.dart';

void main() {
  late ErrorInterceptor interceptor;

  setUp(() {
    interceptor = ErrorInterceptor();
  });

  group('ErrorInterceptor', () {
    test('maps 401 to AuthException', () {
      final handler = _TestErrorHandler();
      interceptor.onError(_makeDioError(statusCode: 401), handler);

      expect(handler.rejected?.error, isA<AuthException>());
    });

    test('maps 403 to AuthException', () {
      final handler = _TestErrorHandler();
      interceptor.onError(_makeDioError(statusCode: 403), handler);

      expect(handler.rejected?.error, isA<AuthException>());
    });

    test('maps 404 to NotFoundException', () {
      final handler = _TestErrorHandler();
      interceptor.onError(_makeDioError(statusCode: 404), handler);

      expect(handler.rejected?.error, isA<NotFoundException>());
    });

    test('maps 409 to ConflictException', () {
      final handler = _TestErrorHandler();
      interceptor.onError(_makeDioError(statusCode: 409), handler);

      expect(handler.rejected?.error, isA<ConflictException>());
    });

    test('maps 500 to ServerException with statusCode', () {
      final handler = _TestErrorHandler();
      interceptor.onError(_makeDioError(statusCode: 500), handler);

      final error = handler.rejected?.error as ServerException;
      expect(error.statusCode, 500);
    });

    test('maps 503 to ServerException', () {
      final handler = _TestErrorHandler();
      interceptor.onError(_makeDioError(statusCode: 503), handler);

      expect(handler.rejected?.error, isA<ServerException>());
    });

    test('maps connection timeout to NetworkException', () {
      final handler = _TestErrorHandler();
      final err = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.connectionTimeout,
      );
      interceptor.onError(err, handler);

      expect(handler.rejected?.error, isA<NetworkException>());
    });

    test('maps receive timeout to TimeoutException', () {
      final handler = _TestErrorHandler();
      final err = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.receiveTimeout,
      );
      interceptor.onError(err, handler);

      expect(
        handler.rejected?.error,
        isA<TimeoutException>(),
      );
    });
  });
}

DioException _makeDioError({required int statusCode}) {
  return DioException(
    requestOptions: RequestOptions(path: '/test'),
    response: Response(
      requestOptions: RequestOptions(path: '/test'),
      statusCode: statusCode,
    ),
    type: DioExceptionType.badResponse,
  );
}

class _TestErrorHandler extends ErrorInterceptorHandler {
  DioException? rejected;

  @override
  void reject(DioException err) {
    rejected = err;
  }
}
