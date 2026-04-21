/// Abstract interface for social login SDKs.
///
/// Real implementations (LINE / Google) will be swapped in
/// once LINE Channel ID and Google OAuth Client ID are provided.
abstract class SocialAuthService {
  /// Triggers LINE Login flow, returns authorization code.
  Future<String> loginWithLine();

  /// Triggers Google Sign-In flow, returns id_token.
  Future<String> loginWithGoogle();

  /// Signs out from the social provider.
  Future<void> signOut();
}

/// Mock implementation for development.
class MockSocialAuthService implements SocialAuthService {
  @override
  Future<String> loginWithLine() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    return 'mock_line_auth_code_12345';
  }

  @override
  Future<String> loginWithGoogle() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    return 'mock_google_id_token_12345';
  }

  @override
  Future<void> signOut() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
  }
}
