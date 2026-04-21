import 'package:dio/dio.dart';

/// Automatically attaches JWT Bearer token to outgoing requests.
///
/// Token management will be fully implemented in Phase 2 (Auth module).
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this.getToken,
    required this.onTokenExpired,
  });

  /// Returns the current access token, or null if not authenticated.
  final Future<String?> Function() getToken;

  /// Called when a 401 response is received — triggers token refresh.
  final Future<void> Function() onTokenExpired;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await getToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401) {
      await onTokenExpired();
    }
    handler.next(err);
  }
}
