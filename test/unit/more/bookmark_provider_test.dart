import 'package:flutter_test/flutter_test.dart';
import 'package:hakka_news/features/more/data/bookmark_repository.dart';
import 'package:hakka_news/features/more/providers/bookmark_provider.dart';

void main() {
  late BookmarkListNotifier notifier;

  setUp(() async {
    notifier = BookmarkListNotifier(
      repository: MockBookmarkRepository(),
    );
    // Wait for constructor's _load() to complete
    await Future<void>.delayed(Duration.zero);
  });

  group('BookmarkListNotifier', () {
    test('starts empty', () {
      expect(notifier.state, isEmpty);
    });

    test('addBookmark adds to state', () async {
      await notifier.addBookmark(
        postId: 1,
        postTitle: '測試文章',
        postExcerpt: '摘要',
      );

      expect(notifier.state.length, 1);
      expect(notifier.state.first.postId, 1);
    });

    test('isBookmarked returns true after adding', () async {
      await notifier.addBookmark(
        postId: 42,
        postTitle: '文章 42',
        postExcerpt: '',
      );

      expect(notifier.isBookmarked(42), true);
      expect(notifier.isBookmarked(999), false);
    });

    test('removeByPostId removes correct bookmark', () async {
      await notifier.addBookmark(
        postId: 1,
        postTitle: '文章 1',
        postExcerpt: '',
      );
      // Small delay to ensure different timestamps for IDs
      await Future<void>.delayed(const Duration(milliseconds: 10));
      await notifier.addBookmark(
        postId: 2,
        postTitle: '文章 2',
        postExcerpt: '',
      );
      await Future<void>.delayed(Duration.zero);

      expect(notifier.state.length, 2);

      await notifier.removeByPostId(1);
      await Future<void>.delayed(Duration.zero);

      expect(notifier.state.length, 1);
      expect(notifier.isBookmarked(1), false);
      expect(notifier.isBookmarked(2), true);
    });

    test('removeById removes correct bookmark', () async {
      await notifier.addBookmark(
        postId: 1,
        postTitle: '文章 1',
        postExcerpt: '',
      );

      final bookmarkId = notifier.state.first.id;
      await notifier.removeById(bookmarkId);

      expect(notifier.state, isEmpty);
    });
  });
}
