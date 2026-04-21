import 'package:dio/dio.dart';

import 'api_client.dart';

/// Self-hosted backend client (Auth, Vote, Bookmark).
///
/// Base URL will be configured once the backend is deployed.
class AppApiClient {
  AppApiClient()
      : _dio = createBaseDio(
          // TODO: Replace with actual backend URL
          baseUrl: 'https://api.hakkanews.tw',
        );

  final Dio _dio;

  Dio get dio => _dio;

  /// Attach JWT Bearer token to the client.
  void setAuthToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  /// Remove JWT Bearer token.
  void clearAuthToken() {
    _dio.options.headers.remove('Authorization');
  }
}
