import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../news/providers/news_providers.dart';

final villageListProvider =
    StateNotifierProvider.family<NewsListNotifier, NewsListState, int>(
        (ref, categoryId) {
  final repo = ref.read(newsRepositoryProvider);
  return NewsListNotifier(repository: repo, categoryId: categoryId);
});
