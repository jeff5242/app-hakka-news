import 'package:flutter_test/flutter_test.dart';
import 'package:hakka_news/core/models/paginated_result.dart';

void main() {
  group('PaginatedResult', () {
    test('hasMore is true when currentPage < totalPages', () {
      const result = PaginatedResult<int>(
        items: [1, 2, 3],
        totalItems: 30,
        totalPages: 3,
        currentPage: 1,
      );
      expect(result.hasMore, true);
    });

    test('hasMore is false when currentPage == totalPages', () {
      const result = PaginatedResult<int>(
        items: [1, 2, 3],
        totalItems: 9,
        totalPages: 3,
        currentPage: 3,
      );
      expect(result.hasMore, false);
    });

    test('isEmpty is true when items is empty', () {
      const result = PaginatedResult<int>(
        items: [],
        totalItems: 0,
        totalPages: 0,
        currentPage: 1,
      );
      expect(result.isEmpty, true);
    });

    test('appendPage merges items and updates pagination', () {
      const page1 = PaginatedResult<int>(
        items: [1, 2],
        totalItems: 4,
        totalPages: 2,
        currentPage: 1,
      );
      const page2 = PaginatedResult<int>(
        items: [3, 4],
        totalItems: 4,
        totalPages: 2,
        currentPage: 2,
      );

      final merged = page1.appendPage(page2);

      expect(merged.items, [1, 2, 3, 4]);
      expect(merged.currentPage, 2);
      expect(merged.totalPages, 2);
      expect(merged.hasMore, false);
    });
  });
}
