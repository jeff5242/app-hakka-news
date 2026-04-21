import 'package:flutter_test/flutter_test.dart';
import 'package:hakka_news/features/news/data/mock_news_repository.dart';
import 'package:hakka_news/features/news/data/news_repository.dart';

void main() {
  late NewsRepository repository;

  setUp(() {
    repository = MockNewsRepository();
  });

  group('MockNewsRepository.getNewsList', () {
    test('returns first page with correct pagination', () async {
      final result = await repository.getNewsList(page: 1, perPage: 10);

      expect(result.items.length, 10);
      expect(result.currentPage, 1);
      expect(result.totalPages, 5); // 50 items / 10 per page
      expect(result.hasMore, true);
    });

    test('returns last page correctly', () async {
      final result = await repository.getNewsList(page: 5, perPage: 10);

      expect(result.items.length, 10);
      expect(result.currentPage, 5);
      expect(result.hasMore, false);
    });

    test('filters by categoryId', () async {
      final result = await repository.getNewsList(categoryId: 1);

      expect(result.items, isNotEmpty);
      for (final article in result.items) {
        expect(article.categoryIds, contains(1));
      }
    });

    test('returns empty when search has no matches', () async {
      final result = await repository.getNewsList(search: 'zzzznotfound');

      expect(result.items, isEmpty);
      expect(result.totalItems, 0);
    });

    test('returns results matching search query', () async {
      final result = await repository.getNewsList(search: '客家');

      expect(result.items, isNotEmpty);
    });
  });

  group('MockNewsRepository.getNewsDetail', () {
    test('returns article with matching id', () async {
      final article = await repository.getNewsDetail(1);

      expect(article.id, 1);
      expect(article.title, isNotEmpty);
      expect(article.content, isNotEmpty);
    });
  });

  group('MockNewsRepository.getCategories', () {
    test('returns non-empty category list with 最新 first', () async {
      final categories = await repository.getCategories();

      expect(categories, isNotEmpty);
      expect(categories.first.name, '最新');
    });
  });

  group('MockNewsRepository.getStickyPosts', () {
    test('returns 3 sticky posts', () async {
      final posts = await repository.getStickyPosts();

      expect(posts.length, 3);
    });

    test('sticky posts have thumbnails', () async {
      final posts = await repository.getStickyPosts();

      for (final post in posts) {
        expect(post.thumbnailUrl, isNotNull);
      }
    });
  });
}
