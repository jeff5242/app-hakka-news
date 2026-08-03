import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/paginated_result.dart';
import '../../../core/providers/core_providers.dart';
import '../data/news_repository.dart';
import '../domain/news_article.dart';
import '../domain/news_category.dart';

// ---------------------------------------------------------------------------
// Repository provider
// ---------------------------------------------------------------------------

final newsRepositoryProvider = Provider<NewsRepository>((ref) {
  return WpNewsRepository(client: ref.read(wpApiClientProvider));
});

// ---------------------------------------------------------------------------
// Categories
// ---------------------------------------------------------------------------

final categoriesProvider = FutureProvider<List<NewsCategory>>((ref) async {
  final categories = await ref.read(newsRepositoryProvider).getCategories();
  return [
    // 「最新」(全部) 虛擬分類 — id=0 由 CategoryTabBar 視為未篩選
    if (categories.every((c) => c.id != 0))
      const NewsCategory(id: 0, name: '最新', slug: 'latest'),
    ...categories,
  ];
});

// ---------------------------------------------------------------------------
// Sticky posts (Hero section)
// ---------------------------------------------------------------------------

final stickyPostsProvider = FutureProvider<List<NewsArticle>>((ref) {
  return ref.read(newsRepositoryProvider).getStickyPosts();
});

// ---------------------------------------------------------------------------
// News list with pagination (per category)
// ---------------------------------------------------------------------------

class NewsListState {
  const NewsListState({
    this.articles = const [],
    this.currentPage = 0,
    this.totalPages = 0,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.isRefreshing = false,
    this.errorMessage,
  });

  final List<NewsArticle> articles;
  final int currentPage;
  final int totalPages;
  final bool isLoading;
  final bool isLoadingMore;
  final bool isRefreshing;
  final String? errorMessage;

  bool get hasMore => currentPage < totalPages;
  bool get isEmpty => articles.isEmpty && !isLoading;

  NewsListState copyWith({
    List<NewsArticle>? articles,
    int? currentPage,
    int? totalPages,
    bool? isLoading,
    bool? isLoadingMore,
    bool? isRefreshing,
    String? errorMessage,
    bool clearError = false,
  }) {
    return NewsListState(
      articles: articles ?? this.articles,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class NewsListNotifier extends StateNotifier<NewsListState> {
  NewsListNotifier({
    required this.repository,
    this.categoryId,
  }) : super(const NewsListState()) {
    loadInitial();
  }

  final NewsRepository repository;
  final int? categoryId;

  Future<void> loadInitial() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final result = await repository.getNewsList(
        page: 1,
        categoryId: categoryId,
      );
      state = NewsListState(
        articles: result.items,
        currentPage: result.currentPage,
        totalPages: result.totalPages,
      );
    } on Exception catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> loadMore() async {
    if (!state.hasMore || state.isLoadingMore) return;

    state = state.copyWith(isLoadingMore: true);
    try {
      final result = await repository.getNewsList(
        page: state.currentPage + 1,
        categoryId: categoryId,
      );
      state = state.copyWith(
        articles: [...state.articles, ...result.items],
        currentPage: result.currentPage,
        totalPages: result.totalPages,
        isLoadingMore: false,
      );
    } on Exception catch (e) {
      debugPrint('loadMore error: $e');
      state = state.copyWith(isLoadingMore: false);
    }
  }

  Future<void> refresh() async {
    state = state.copyWith(isRefreshing: true, clearError: true);
    try {
      final result = await repository.getNewsList(
        page: 1,
        categoryId: categoryId,
      );
      state = NewsListState(
        articles: result.items,
        currentPage: result.currentPage,
        totalPages: result.totalPages,
      );
    } on Exception catch (e) {
      state = state.copyWith(
        isRefreshing: false,
        errorMessage: e.toString(),
      );
    }
  }
}

/// Family provider keyed by categoryId (null = all/latest).
final newsListProvider = StateNotifierProvider.family<
    NewsListNotifier, NewsListState, int?>(
  (ref, categoryId) {
    final repo = ref.read(newsRepositoryProvider);
    return NewsListNotifier(repository: repo, categoryId: categoryId);
  },
);

// ---------------------------------------------------------------------------
// News detail
// ---------------------------------------------------------------------------

final newsDetailProvider =
    FutureProvider.family<NewsArticle, int>((ref, id) {
  return ref.read(newsRepositoryProvider).getNewsDetail(id);
});

// ---------------------------------------------------------------------------
// Search
// ---------------------------------------------------------------------------

final newsSearchQueryProvider = StateProvider<String>((ref) => '');

final newsSearchResultProvider =
    FutureProvider<PaginatedResult<NewsArticle>>((ref) {
  final query = ref.watch(newsSearchQueryProvider);
  if (query.isEmpty) {
    return const PaginatedResult<NewsArticle>(
      items: [],
      totalItems: 0,
      totalPages: 0,
      currentPage: 0,
    );
  }
  return ref.read(newsRepositoryProvider).getNewsList(search: query);
});
