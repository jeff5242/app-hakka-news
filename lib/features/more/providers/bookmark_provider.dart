import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/bookmark_repository.dart';
import '../domain/bookmark.dart';

final bookmarkRepositoryProvider = Provider<BookmarkRepository>((ref) {
  return MockBookmarkRepository();
});

class BookmarkListNotifier extends StateNotifier<List<Bookmark>> {
  BookmarkListNotifier({required this.repository}) : super(const []) {
    _load();
  }

  final BookmarkRepository repository;

  Future<void> _load() async {
    state = await repository.getBookmarks();
  }

  Future<void> addBookmark({
    required int postId,
    required String postTitle,
    required String postExcerpt,
    String? postThumbnail,
  }) async {
    final bookmark = Bookmark(
      id: 'bk_${DateTime.now().millisecondsSinceEpoch}',
      userId: '',
      postId: postId,
      postTitle: postTitle,
      postExcerpt: postExcerpt,
      postThumbnail: postThumbnail,
      createdAt: DateTime.now(),
    );
    await repository.addBookmark(bookmark);
    await _load();
  }

  Future<void> removeByPostId(int postId) async {
    final bookmark = state.where((b) => b.postId == postId).firstOrNull;
    if (bookmark != null) {
      await repository.removeBookmark(bookmark.id);
      await _load();
    }
  }

  Future<void> removeById(String bookmarkId) async {
    await repository.removeBookmark(bookmarkId);
    await _load();
  }

  bool isBookmarked(int postId) {
    return state.any((b) => b.postId == postId);
  }
}

final bookmarkListProvider =
    StateNotifierProvider<BookmarkListNotifier, List<Bookmark>>((ref) {
  return BookmarkListNotifier(
    repository: ref.read(bookmarkRepositoryProvider),
  );
});
