import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Secure storage for JWT tokens.
class TokenStorage {
  TokenStorage({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _accessTokenKey = 'access_token';
  static const _refreshTokenKey = 'refresh_token';
  static const _tokenExpiryKey = 'token_expiry';

  Future<String?> getAccessToken() => _storage.read(key: _accessTokenKey);

  Future<String?> getRefreshToken() => _storage.read(key: _refreshTokenKey);

  Future<DateTime?> getTokenExpiry() async {
    final value = await _storage.read(key: _tokenExpiryKey);
    if (value == null) return null;
    return DateTime.tryParse(value);
  }

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
    required DateTime expiry,
  }) async {
    await Future.wait([
      _storage.write(key: _accessTokenKey, value: accessToken),
      _storage.write(key: _refreshTokenKey, value: refreshToken),
      _storage.write(key: _tokenExpiryKey, value: expiry.toIso8601String()),
    ]);
  }

  Future<void> clearTokens() async {
    await Future.wait([
      _storage.delete(key: _accessTokenKey),
      _storage.delete(key: _refreshTokenKey),
      _storage.delete(key: _tokenExpiryKey),
    ]);
  }

  /// Returns true if access token exists and is not expired.
  Future<bool> hasValidToken() async {
    final token = await getAccessToken();
    if (token == null) return false;
    final expiry = await getTokenExpiry();
    if (expiry == null) return false;
    return expiry.isAfter(DateTime.now());
  }

  /// Returns true if token will expire within [threshold].
  Future<bool> isTokenExpiringSoon({
    Duration threshold = const Duration(minutes: 5),
  }) async {
    final expiry = await getTokenExpiry();
    if (expiry == null) return true;
    return expiry.isBefore(DateTime.now().add(threshold));
  }
}
