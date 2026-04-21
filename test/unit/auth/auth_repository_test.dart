import 'package:flutter_test/flutter_test.dart';
import 'package:hakka_news/core/exceptions/app_exceptions.dart';
import 'package:hakka_news/features/auth/data/auth_repository.dart';

void main() {
  late MockAuthRepository repository;

  setUp(() {
    repository = MockAuthRepository();
  });

  group('MockAuthRepository', () {
    test('loginWithLine returns user with provider=line', () async {
      final user = await repository.loginWithLine();

      expect(user.provider, 'line');
      expect(user.nickname, '客家小明');
    });

    test('loginWithGoogle returns user with provider=google', () async {
      final user = await repository.loginWithGoogle();

      expect(user.provider, 'google');
      expect(user.nickname, '客家小花');
      expect(user.email, 'test@example.com');
    });

    test('loginWithLine sets valid token', () async {
      await repository.loginWithLine();

      expect(await repository.hasValidToken(), true);
      expect(await repository.getAccessToken(), isNotNull);
    });

    test('logout clears token and user', () async {
      await repository.loginWithLine();
      await repository.logout();

      expect(await repository.hasValidToken(), false);
      expect(await repository.getAccessToken(), isNull);
      expect(await repository.restoreSession(), isNull);
    });

    test('refreshToken succeeds when logged in', () async {
      await repository.loginWithLine();

      await expectLater(repository.refreshToken(), completes);
    });

    test('refreshToken throws AuthException when not logged in', () async {
      expect(
        () => repository.refreshToken(),
        throwsA(isA<AuthException>()),
      );
    });

    test('restoreSession returns user after login', () async {
      await repository.loginWithLine();

      final user = await repository.restoreSession();

      expect(user, isNotNull);
      expect(user!.nickname, '客家小明');
    });

    test('restoreSession returns null before login', () async {
      final user = await repository.restoreSession();

      expect(user, isNull);
    });
  });
}
