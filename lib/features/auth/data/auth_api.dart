import '../../../core/network/app_api_client.dart';
import '../domain/auth_result.dart';

/// API calls for authentication.
class AuthApi {
  AuthApi({required this.client});

  final AppApiClient client;

  /// Exchange LINE authorization code for JWT.
  Future<AuthResult> loginWithLine(String code) async {
    final response = await client.dio.post<Map<String, dynamic>>(
      '/api/auth/line',
      data: {'code': code},
    );
    return AuthResult.fromJson(response.data!);
  }

  /// Exchange Google id_token for JWT.
  Future<AuthResult> loginWithGoogle(String idToken) async {
    final response = await client.dio.post<Map<String, dynamic>>(
      '/api/auth/google',
      data: {'id_token': idToken},
    );
    return AuthResult.fromJson(response.data!);
  }

  /// Refresh JWT tokens.
  Future<AuthResult> refreshToken(String refreshToken) async {
    final response = await client.dio.post<Map<String, dynamic>>(
      '/api/auth/refresh',
      data: {'refresh_token': refreshToken},
    );
    return AuthResult.fromJson(response.data!);
  }

  /// Logout (invalidate tokens server-side).
  Future<void> logout() async {
    await client.dio.post<void>('/api/auth/logout');
  }
}
