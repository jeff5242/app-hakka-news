import '../../../core/models/paginated_result.dart';
import '../../../core/network/wp_api_client.dart';
import '../domain/news_article.dart';
import '../domain/news_category.dart';

/// Abstract interface for news data access.
abstract class NewsRepository {
  Future<PaginatedResult<NewsArticle>> getNewsList({
    int page = 1,
    int perPage = 10,
    int? categoryId,
    String? search,
  });

  Future<NewsArticle> getNewsDetail(int id);

  Future<List<NewsCategory>> getCategories();

  Future<List<NewsArticle>> getStickyPosts();

  /// Gets articles that contain video content (format=video or has video embed).
  Future<PaginatedResult<NewsArticle>> getVideoArticles({
    int page = 1,
    int perPage = 10,
  });
}

/// Real implementation using WordPress REST API.
class WpNewsRepository implements NewsRepository {
  WpNewsRepository({required this.client});

  final WpApiClient client;

  @override
  Future<PaginatedResult<NewsArticle>> getNewsList({
    int page = 1,
    int perPage = 10,
    int? categoryId,
    String? search,
  }) async {
    final params = <String, dynamic>{
      'page': page,
      'per_page': perPage,
      // ignore: use_null_aware_elements
      if (categoryId case final id?) 'categories': id,
      if (search != null && search.isNotEmpty) 'search': search,
    };

    final response = await client.getWithEmbed('/posts', queryParameters: params);
    final pagination = WpApiClient.parsePagination(response);

    final items = (response.data as List<dynamic>)
        .map((e) => NewsArticle.fromWpJson(e as Map<String, dynamic>))
        .toList();

    return PaginatedResult(
      items: items,
      totalItems: pagination.total,
      totalPages: pagination.totalPages,
      currentPage: page,
    );
  }

  @override
  Future<NewsArticle> getNewsDetail(int id) async {
    final response = await client.getWithEmbed('/posts/$id');
    return NewsArticle.fromWpJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<List<NewsCategory>> getCategories() async {
    final response = await client.dio.get<List<dynamic>>(
      '/categories',
      queryParameters: {
        'per_page': 100,
        'hide_empty': true,
        'orderby': 'count',
        'order': 'desc',
      },
    );
    return response.data!
        .map((e) => NewsCategory.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<PaginatedResult<NewsArticle>> getVideoArticles({
    int page = 1,
    int perPage = 10,
  }) async {
    // Strategy: fetch posts with format=video, or fall back to searching
    // all posts and filtering those with embedded video URLs.
    final response = await client.getWithEmbed(
      '/posts',
      queryParameters: {
        'page': page,
        'per_page': perPage,
        // WP post format filter — requires theme support
        // If not supported, will return all posts and we filter client-side
      },
    );
    final pagination = WpApiClient.parsePagination(response);
    final allItems = (response.data as List<dynamic>)
        .map((e) => NewsArticle.fromWpJson(e as Map<String, dynamic>))
        .toList();

    // Filter to only articles with video content
    final videoItems = allItems.where((a) => a.hasVideo).toList();

    return PaginatedResult(
      items: videoItems,
      totalItems: pagination.total,
      totalPages: pagination.totalPages,
      currentPage: page,
    );
  }

  @override
  Future<List<NewsArticle>> getStickyPosts() async {
    final response = await client.getWithEmbed(
      '/posts',
      queryParameters: {
        'sticky': true,
        'per_page': 3,
      },
    );
    return (response.data as List<dynamic>)
        .map((e) => NewsArticle.fromWpJson(e as Map<String, dynamic>))
        .toList();
  }
}
