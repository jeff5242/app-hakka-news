import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/news_repository.dart';
import '../domain/news_article.dart';
import 'news_providers.dart';

class VideoListState {
  const VideoListState({
    this.articles = const [],
    this.currentPage = 0,
    this.totalPages = 0,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.errorMessage,
  });

  final List<NewsArticle> articles;
  final int currentPage;
  final int totalPages;
  final bool isLoading;
  final bool isLoadingMore;
  final String? errorMessage;

  bool get hasMore => currentPage < totalPages;
  bool get isEmpty => articles.isEmpty && !isLoading;
}

class VideoListNotifier extends StateNotifier<VideoListState> {
  VideoListNotifier({required this.repository})
      : super(const VideoListState()) {
    loadInitial();
  }

  final NewsRepository repository;

  Future<void> loadInitial() async {
    state = const VideoListState(isLoading: true);
    try {
      final result = await repository.getVideoArticles(page: 1);
      final validArticles = result.items.where((a) => a.hasVideo).toList();
      state = VideoListState(
        articles: validArticles,
        currentPage: result.currentPage,
        totalPages: result.totalPages,
      );
    } on Exception catch (e) {
      debugPrint('Video load error: $e');
      state = VideoListState(errorMessage: e.toString());
    }
  }

  Future<void> loadMore() async {
    if (!state.hasMore || state.isLoadingMore) return;

    state = VideoListState(
      articles: state.articles,
      currentPage: state.currentPage,
      totalPages: state.totalPages,
      isLoadingMore: true,
    );
    try {
      final result = await repository.getVideoArticles(
        page: state.currentPage + 1,
      );
      final validArticles = result.items.where((a) => a.hasVideo).toList();
      state = VideoListState(
        articles: [...state.articles, ...validArticles],
        currentPage: result.currentPage,
        totalPages: result.totalPages,
      );
    } on Exception catch (e) {
      debugPrint('Video loadMore error: $e');
      state = VideoListState(
        articles: state.articles,
        currentPage: state.currentPage,
        totalPages: state.totalPages,
      );
    }
  }

  Future<void> refresh() async {
    await loadInitial();
  }
}

final videoListProvider =
    StateNotifierProvider<VideoListNotifier, VideoListState>((ref) {
  return VideoListNotifier(
    repository: ref.read(newsRepositoryProvider),
  );
});
