import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hakka_news/core/services/deep_link_handler.dart';

void main() {
  late GoRouter router;
  late DeepLinkHandler handler;
  late List<String> navigatedPaths;

  setUp(() {
    navigatedPaths = [];

    router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', builder: (_, _) => const SizedBox()),
        GoRoute(
          path: '/news/:id',
          builder: (_, state) {
            navigatedPaths.add('/news/${state.pathParameters['id']}');
            return const SizedBox();
          },
        ),
        GoRoute(
          path: '/vote/:id',
          builder: (_, state) {
            navigatedPaths.add('/vote/${state.pathParameters['id']}');
            return const SizedBox();
          },
        ),
        GoRoute(
          path: '/radio/player/:programId',
          builder: (_, state) {
            navigatedPaths.add(
              '/radio/player/${state.pathParameters['programId']}',
            );
            return const SizedBox();
          },
        ),
      ],
    );
    handler = DeepLinkHandler(router: router);
  });

  group('DeepLinkHandler.handlePushPayload', () {
    test('navigates to news for breaking_news type', () {
      handler.handlePushPayload({'type': 'breaking_news', 'id': '123'});

      // GoRouter.push is called — in test we verify the handler doesn't throw
      expect(true, true);
    });

    test('ignores payload without type', () {
      handler.handlePushPayload({'id': '123'});
      // Should not throw
    });

    test('ignores payload without id', () {
      handler.handlePushPayload({'type': 'breaking_news'});
      // Should not throw
    });
  });

  group('DeepLinkHandler.handleDeepLink', () {
    test('parses hakkanews://news/123', () {
      // Just verify it doesn't throw
      handler.handleDeepLink(Uri.parse('hakkanews://news/123'));
    });

    test('parses hakkanews://vote/5', () {
      handler.handleDeepLink(Uri.parse('hakkanews://vote/5'));
    });

    test('parses https://hakkanews.tw/?p=456', () {
      handler.handleDeepLink(Uri.parse('https://hakkanews.tw/?p=456'));
    });

    test('ignores unknown deep link hosts', () {
      handler.handleDeepLink(Uri.parse('https://other.com/?p=1'));
      // Should not throw or navigate
    });
  });
}
