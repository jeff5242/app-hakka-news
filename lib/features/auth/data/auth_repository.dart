import '../../../core/exceptions/app_exceptions.dart';
import '../domain/auth_result.dart';
import '../domain/user.dart';
import 'auth_api.dart';
import 'social_auth_service.dart';
import 'token_storage.dart';

/// Orchestrates authentication flow.
abstract class AuthRepository {
  Future<User> loginWithLine();
  Future<User> loginWithGoogle();
  Future<void> refreshToken();
  Future<void> logout();
  Future<String?> getAccessToken();
  Future<bool> hasValidToken();
  Future<User?> restoreSession();
}

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required this.authApi,
    required this.socialAuth,
    required this.tokenStorage,
  });

  final AuthApi authApi;
  final SocialAuthService socialAuth;
  final TokenStorage tokenStorage;

  User? _currentUser;

  @override
  Future<User> loginWithLine() async {
    final code = await socialAuth.loginWithLine();
    final result = await authApi.loginWithLine(code);
    await _saveAuthResult(result);
    return result.user!;
  }

  @override
  Future<User> loginWithGoogle() async {
    final idToken = await socialAuth.loginWithGoogle();
    final result = await authApi.loginWithGoogle(idToken);
    await _saveAuthResult(result);
    return result.user!;
  }

  @override
  Future<void> refreshToken() async {
    final refreshToken = await tokenStorage.getRefreshToken();
    if (refreshToken == null) {
      throw const AuthException(message: 'No refresh token available');
    }
    final result = await authApi.refreshToken(refreshToken);
    await _saveAuthResult(result);
  }

  @override
  Future<void> logout() async {
    try {
      await authApi.logout();
    } on AppException {
      // Ignore server errors during logout — clear local state anyway
    }
    await socialAuth.signOut();
    await tokenStorage.clearTokens();
    _currentUser = null;
  }

  @override
  Future<String?> getAccessToken() => tokenStorage.getAccessToken();

  @override
  Future<bool> hasValidToken() => tokenStorage.hasValidToken();

  @override
  Future<User?> restoreSession() async {
    final hasToken = await tokenStorage.hasValidToken();
    if (!hasToken) {
      // Try refresh
      final refreshToken = await tokenStorage.getRefreshToken();
      if (refreshToken == null) return null;
      try {
        await this.refreshToken();
      } on AppException {
        return null;
      }
    }
    return _currentUser;
  }

  Future<void> _saveAuthResult(AuthResult result) async {
    await tokenStorage.saveTokens(
      accessToken: result.accessToken,
      refreshToken: result.refreshToken,
      expiry: result.expiry,
    );
    if (result.user != null) {
      _currentUser = result.user;
    }
  }
}

/// Mock implementation that doesn't hit any server.
class MockAuthRepository implements AuthRepository {
  User? _currentUser;
  String? _accessToken;
  bool _isLoggedIn = false;

  @override
  Future<User> loginWithLine() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    _currentUser = const User(
      id: 'mock-user-001',
      provider: 'line',
      providerId: 'U1234567890',
      nickname: '客家小明',
      avatarUrl: null,
      isNewUser: false,
    );
    _accessToken = 'mock_jwt_token';
    _isLoggedIn = true;
    return _currentUser!;
  }

  @override
  Future<User> loginWithGoogle() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    _currentUser = const User(
      id: 'mock-user-002',
      provider: 'google',
      providerId: 'google-uid-123',
      nickname: '客家小花',
      email: 'test@example.com',
      isNewUser: true,
    );
    _accessToken = 'mock_jwt_token_google';
    _isLoggedIn = true;
    return _currentUser!;
  }

  @override
  Future<void> refreshToken() async {
    if (!_isLoggedIn) {
      throw const AuthException(message: 'Not logged in');
    }
    await Future<void>.delayed(const Duration(milliseconds: 100));
    _accessToken = 'mock_jwt_refreshed';
  }

  @override
  Future<void> logout() async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    _currentUser = null;
    _accessToken = null;
    _isLoggedIn = false;
  }

  @override
  Future<String?> getAccessToken() async => _accessToken;

  @override
  Future<bool> hasValidToken() async => _isLoggedIn;

  @override
  Future<User?> restoreSession() async => _currentUser;
}
