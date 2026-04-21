import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/bookmark.dart';

/// Bookmark repository using SharedPreferences for local-first storage.
abstract class BookmarkRepository {
  Future<List<Bookmark>> getBookmarks();
  Future<Bookmark> addBookmark(Bookmark bookmark);
  Future<void> removeBookmark(String bookmarkId);
  Future<bool> isBookmarked(int postId);
}

class LocalBookmarkRepository implements BookmarkRepository {
  LocalBookmarkRepository({required this.prefs});

  final SharedPreferences prefs;
  static const _key = 'bookmarks';

  @override
  Future<List<Bookmark>> getBookmarks() async {
    final raw = prefs.getStringList(_key) ?? [];
    return raw
        .map((s) {
          try {
            return Bookmark.fromJson(
              jsonDecode(s) as Map<String, dynamic>,
            );
          } on FormatException {
            return null;
          }
        })
        .whereType<Bookmark>()
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<Bookmark> addBookmark(Bookmark bookmark) async {
    final bookmarks = await getBookmarks();
    // Prevent duplicates
    bookmarks.removeWhere((b) => b.postId == bookmark.postId);
    bookmarks.insert(0, bookmark);
    await _save(bookmarks);
    return bookmark;
  }

  @override
  Future<void> removeBookmark(String bookmarkId) async {
    final bookmarks = await getBookmarks();
    bookmarks.removeWhere((b) => b.id == bookmarkId);
    await _save(bookmarks);
  }

  @override
  Future<bool> isBookmarked(int postId) async {
    final bookmarks = await getBookmarks();
    return bookmarks.any((b) => b.postId == postId);
  }

  Future<void> _save(List<Bookmark> bookmarks) async {
    final raw = bookmarks.map((b) => jsonEncode(b.toJson())).toList();
    await prefs.setStringList(_key, raw);
  }
}

/// Mock that works without SharedPreferences instance.
class MockBookmarkRepository implements BookmarkRepository {
  final _bookmarks = <Bookmark>[];

  @override
  Future<List<Bookmark>> getBookmarks() async => List.of(_bookmarks);

  @override
  Future<Bookmark> addBookmark(Bookmark bookmark) async {
    _bookmarks.removeWhere((b) => b.postId == bookmark.postId);
    _bookmarks.insert(0, bookmark);
    return bookmark;
  }

  @override
  Future<void> removeBookmark(String bookmarkId) async {
    _bookmarks.removeWhere((b) => b.id == bookmarkId);
  }

  @override
  Future<bool> isBookmarked(int postId) async {
    return _bookmarks.any((b) => b.postId == postId);
  }
}
