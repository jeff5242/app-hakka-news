import 'package:flutter_test/flutter_test.dart';
import 'package:hakka_news/features/more/data/bookmark_repository.dart';
import 'package:hakka_news/features/more/domain/bookmark.dart';

void main() {
  late MockBookmarkRepository repository;

  Bookmark makeBookmark(int postId) => Bookmark(
        id: 'bk_$postId',
        userId: 'user1',
        postId: postId,
        postTitle: '文章 $postId',
        postExcerpt: '摘要 $postId',
        createdAt: DateTime.now(),
      );

  setUp(() {
    repository = MockBookmarkRepository();
  });

  group('MockBookmarkRepository', () {
    test('addBookmark stores and returns bookmark', () async {
      final bookmark = await repository.addBookmark(makeBookmark(1));

      expect(bookmark.postId, 1);
      final list = await repository.getBookmarks();
      expect(list.length, 1);
    });

    test('removeBookmark removes by id', () async {
      await repository.addBookmark(makeBookmark(1));
      await repository.addBookmark(makeBookmark(2));

      await repository.removeBookmark('bk_1');

      final list = await repository.getBookmarks();
      expect(list.length, 1);
      expect(list.first.postId, 2);
    });

    test('isBookmarked returns correct status', () async {
      await repository.addBookmark(makeBookmark(1));

      expect(await repository.isBookmarked(1), true);
      expect(await repository.isBookmarked(999), false);
    });

    test('addBookmark prevents duplicates by postId', () async {
      await repository.addBookmark(makeBookmark(1));
      await repository.addBookmark(makeBookmark(1));

      final list = await repository.getBookmarks();
      expect(list.length, 1);
    });

    test('getBookmarks returns empty initially', () async {
      final list = await repository.getBookmarks();
      expect(list, isEmpty);
    });
  });
}
