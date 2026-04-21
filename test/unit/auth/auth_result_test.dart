import 'package:flutter_test/flutter_test.dart';
import 'package:hakka_news/features/auth/domain/auth_result.dart';

void main() {
  group('AuthResult.fromJson', () {
    test('parses complete response with user', () {
      final json = {
        'access_token': 'jwt_abc123',
        'refresh_token': 'refresh_xyz',
        'expires_in': 86400,
        'user': {
          'id': 'user-001',
          'provider': 'line',
          'provider_id': 'U12345',
          'nickname': '小明',
          'avatar_url': 'https://example.com/avatar.jpg',
          'is_new_user': true,
        },
      };

      final result = AuthResult.fromJson(json);

      expect(result.accessToken, 'jwt_abc123');
      expect(result.refreshToken, 'refresh_xyz');
      expect(result.expiresIn, 86400);
      expect(result.user, isNotNull);
      expect(result.user!.nickname, '小明');
      expect(result.user!.isNewUser, true);
    });

    test('parses response without user (refresh)', () {
      final json = {
        'access_token': 'jwt_new',
        'refresh_token': 'refresh_new',
        'expires_in': 86400,
      };

      final result = AuthResult.fromJson(json);

      expect(result.accessToken, 'jwt_new');
      expect(result.user, isNull);
    });

    test('expiry is approximately now + expiresIn', () {
      final json = {
        'access_token': 'jwt',
        'refresh_token': 'refresh',
        'expires_in': 3600,
      };

      final before = DateTime.now();
      final result = AuthResult.fromJson(json);
      final after = DateTime.now();

      final expectedMin = before.add(const Duration(seconds: 3600));
      final expectedMax = after.add(const Duration(seconds: 3600));

      expect(result.expiry.isAfter(expectedMin.subtract(const Duration(seconds: 1))), true);
      expect(result.expiry.isBefore(expectedMax.add(const Duration(seconds: 1))), true);
    });
  });
}
