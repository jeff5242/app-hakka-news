import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/exceptions/app_exceptions.dart';
import '../data/auth_repository.dart';
import 'auth_state.dart';

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier({required this.repository}) : super(const AuthState());

  final AuthRepository repository;

  /// Called at app startup — tries to restore session from stored token.
  Future<void> initialize() async {
    try {
      final user = await repository.restoreSession();
      if (user != null) {
        state = AuthState(
          status: AuthStatus.authenticated,
          user: user,
        );
      } else {
        final hasToken = await repository.hasValidToken();
        if (hasToken) {
          // Token exists but no user data — still authenticated
          state = const AuthState(status: AuthStatus.authenticated);
        } else {
          state = const AuthState(status: AuthStatus.unauthenticated);
        }
      }
    } on AppException {
      state = const AuthState(status: AuthStatus.unauthenticated);
    }
  }

  Future<void> loginWithLine() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await repository.loginWithLine();
      state = AuthState(
        status: AuthStatus.authenticated,
        user: user,
      );
    } on AppException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.message,
      );
    }
  }

  Future<void> loginWithGoogle() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await repository.loginWithGoogle();
      state = AuthState(
        status: AuthStatus.authenticated,
        user: user,
      );
    } on AppException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.message,
      );
    }
  }

  void enterGuestMode() {
    state = const AuthState(status: AuthStatus.guest);
  }

  Future<void> logout() async {
    try {
      await repository.logout();
    } on AppException catch (e) {
      debugPrint('Logout error: ${e.message}');
    }
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  /// Attempts to refresh the token silently.
  /// On failure, degrades to guest mode instead of forcing login.
  Future<void> silentRefresh() async {
    try {
      await repository.refreshToken();
    } on AppException {
      state = const AuthState(status: AuthStatus.guest);
    }
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }
}

/// Provider for AuthNotifier.
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return AuthNotifier(repository: repository);
});

/// Auth repository provider — defaults to MockAuthRepository.
/// Switch to AuthRepositoryImpl when backend is ready.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return MockAuthRepository();
});
