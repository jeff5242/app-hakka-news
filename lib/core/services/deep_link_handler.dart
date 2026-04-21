import 'package:go_router/go_router.dart';

/// Handles deep link and push notification navigation.
///
/// URL patterns:
/// - hakkanews://news/{id}         → NewsDetailScreen
/// - hakkanews://vote/{id}         → VoteDetailScreen
/// - hakkanews://radio/{programId} → RadioPlayerScreen
/// - https://hakkanews.tw/?p={id}  → NewsDetailScreen
class DeepLinkHandler {
  DeepLinkHandler({required this.router});

  final GoRouter router;

  /// Navigates based on a push notification payload.
  void handlePushPayload(Map<String, dynamic> payload) {
    final type = payload['type'] as String?;
    final id = payload['id'] as String?;

    if (type == null || id == null) return;

    switch (type) {
      case 'breaking_news':
        router.push('/news/$id');
      case 'new_poll':
        router.push('/vote/$id');
      case 'new_program':
        router.push('/radio/player/$id');
    }
  }

  /// Parses a deep link URI and navigates.
  void handleDeepLink(Uri uri) {
    // Custom scheme: hakkanews://news/123
    if (uri.scheme == 'hakkanews') {
      final path = uri.host;
      final segments = uri.pathSegments;
      switch (path) {
        case 'news' when segments.isNotEmpty:
          router.push('/news/${segments.first}');
        case 'vote' when segments.isNotEmpty:
          router.push('/vote/${segments.first}');
        case 'radio' when segments.isNotEmpty:
          router.push('/radio/player/${segments.first}');
      }
      return;
    }

    // WordPress URL: https://hakkanews.tw/?p=123
    if (uri.host == 'hakkanews.tw') {
      final postId = uri.queryParameters['p'];
      if (postId != null) {
        router.push('/news/$postId');
      }
    }
  }
}
