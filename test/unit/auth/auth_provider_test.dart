import 'package:flutter_test/flutter_test.dart';
import 'package:hakka_news/features/auth/data/auth_repository.dart';
import 'package:hakka_news/features/auth/providers/auth_provider.dart';
import 'package:hakka_news/features/auth/providers/auth_state.dart';

void main() {
  late AuthNotifier notifier;
  late MockAuthRepository repository;

  setUp(() {
    repository = MockAuthRepository();
    notifier = AuthNotifier(repository: repository);
  });

  group('AuthNotifier', () {
    test('initial state is unknown', () {
      expect(notifier.state.status, AuthStatus.unknown);
    });

    test('initialize with no token → unauthenticated', () async {
      await notifier.initialize();

      expect(notifier.state.status, AuthStatus.unauthenticated);
    });

    test('loginWithLine → authenticated with user', () async {
      await notifier.loginWithLine();

      expect(notifier.state.status, AuthStatus.authenticated);
      expect(notifier.state.user, isNotNull);
      expect(notifier.state.user!.provider, 'line');
    });

    test('loginWithGoogle → authenticated with user', () async {
      await notifier.loginWithGoogle();

      expect(notifier.state.status, AuthStatus.authenticated);
      expect(notifier.state.user, isNotNull);
      expect(notifier.state.user!.provider, 'google');
    });

    test('enterGuestMode → guest status', () {
      notifier.enterGuestMode();

      expect(notifier.state.status, AuthStatus.guest);
      expect(notifier.state.user, isNull);
    });

    test('logout → unauthenticated', () async {
      await notifier.loginWithLine();
      await notifier.logout();

      expect(notifier.state.status, AuthStatus.unauthenticated);
      expect(notifier.state.user, isNull);
    });

    test('isLoading is true during login', () async {
      // We can check the state transitions
      final states = <AuthState>[];
      notifier.addListener(states.add);

      await notifier.loginWithLine();

      // Should have at least: loading state, then authenticated state
      expect(states.any((s) => s.isLoading), true);
      expect(states.last.isLoading, false);
      expect(states.last.status, AuthStatus.authenticated);
    });

    test('silentRefresh failure degrades to guest', () async {
      // Not logged in, so refresh should fail
      await notifier.silentRefresh();

      expect(notifier.state.status, AuthStatus.guest);
    });

    test('clearError removes error message', () async {
      // Force an error state
      notifier.enterGuestMode();
      notifier.clearError();

      expect(notifier.state.errorMessage, isNull);
    });
  });

  group('AuthState', () {
    test('isAuthenticated is true for authenticated status', () {
      const state = AuthState(status: AuthStatus.authenticated);
      expect(state.isAuthenticated, true);
      expect(state.isGuest, false);
    });

    test('isGuest is true for guest status', () {
      const state = AuthState(status: AuthStatus.guest);
      expect(state.isGuest, true);
      expect(state.isAuthenticated, false);
    });

    test('canAccessProtected is true only for authenticated', () {
      const authed = AuthState(status: AuthStatus.authenticated);
      const guest = AuthState(status: AuthStatus.guest);

      expect(authed.canAccessProtected, true);
      expect(guest.canAccessProtected, false);
    });

    test('copyWith preserves fields', () {
      const state = AuthState(
        status: AuthStatus.authenticated,
        isLoading: false,
      );
      final next = state.copyWith(isLoading: true);

      expect(next.status, AuthStatus.authenticated);
      expect(next.isLoading, true);
    });
  });
}
