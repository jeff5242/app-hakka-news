import 'package:flutter_test/flutter_test.dart';
import 'package:hakka_news/features/news/data/mock_news_repository.dart';
import 'package:hakka_news/features/news/providers/news_providers.dart';

void main() {
  late NewsListNotifier notifier;

  setUp(() {
    notifier = NewsListNotifier(
      repository: MockNewsRepository(),
    );
  });

  group('NewsListNotifier', () {
    test('initial load populates articles', () async {
      // Constructor calls loadInitial, wait for it
      await Future<void>.delayed(const Duration(milliseconds: 600));

      expect(notifier.state.articles, isNotEmpty);
      expect(notifier.state.currentPage, 1);
      expect(notifier.state.isLoading, false);
    });

    test('loadMore appends articles and increments page', () async {
      await Future<void>.delayed(const Duration(milliseconds: 600));
      final initialCount = notifier.state.articles.length;

      await notifier.loadMore();

      expect(notifier.state.articles.length, greaterThan(initialCount));
      expect(notifier.state.currentPage, 2);
    });

    test('loadMore does nothing when no more pages', () async {
      await Future<void>.delayed(const Duration(milliseconds: 600));

      // Load all pages
      while (notifier.state.hasMore) {
        await notifier.loadMore();
      }

      final count = notifier.state.articles.length;
      await notifier.loadMore(); // Should do nothing
      expect(notifier.state.articles.length, count);
    });

    test('refresh resets to page 1', () async {
      await Future<void>.delayed(const Duration(milliseconds: 600));
      await notifier.loadMore(); // Go to page 2
      expect(notifier.state.currentPage, 2);

      await notifier.refresh();

      expect(notifier.state.currentPage, 1);
      expect(notifier.state.isRefreshing, false);
    });
  });

  group('NewsListNotifier with categoryId', () {
    test('loads articles for specific category', () async {
      final catNotifier = NewsListNotifier(
        repository: MockNewsRepository(),
        categoryId: 1,
      );
      await Future<void>.delayed(const Duration(milliseconds: 600));

      expect(catNotifier.state.articles, isNotEmpty);
      for (final article in catNotifier.state.articles) {
        expect(article.categoryIds, contains(1));
      }
    });
  });

  group('NewsListState', () {
    test('hasMore is true when currentPage < totalPages', () {
      const state = NewsListState(currentPage: 1, totalPages: 3);
      expect(state.hasMore, true);
    });

    test('hasMore is false when currentPage >= totalPages', () {
      const state = NewsListState(currentPage: 3, totalPages: 3);
      expect(state.hasMore, false);
    });

    test('isEmpty is true when no articles and not loading', () {
      const state = NewsListState();
      expect(state.isEmpty, true);
    });

    test('isEmpty is false when loading', () {
      const state = NewsListState(isLoading: true);
      expect(state.isEmpty, false);
    });
  });
}
