import 'package:dio/dio.dart';

import 'api_client.dart';

/// WordPress REST API client for hakkanews.tw.
///
/// Handles WP-specific concerns:
/// - Auto-appends `_embed` for related resources
/// - Parses pagination from response headers (X-WP-Total, X-WP-TotalPages)
class WpApiClient {
  WpApiClient()
      : _dio = createBaseDio(
          baseUrl: 'https://hakkanews.tw/wp-json/wp/v2',
        );

  final Dio _dio;

  Dio get dio => _dio;

  /// GET with automatic `_embed` parameter.
  Future<Response<dynamic>> getWithEmbed(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) {
    final params = <String, dynamic>{
      '_embed': '',
      ...?queryParameters,
    };
    return _dio.get<dynamic>(path, queryParameters: params);
  }

  /// Parse pagination info from WP response headers.
  static ({int total, int totalPages}) parsePagination(
    Response<dynamic> response,
  ) {
    final total = int.tryParse(
          response.headers.value('X-WP-Total') ?? '',
        ) ??
        0;
    final totalPages = int.tryParse(
          response.headers.value('X-WP-TotalPages') ?? '',
        ) ??
        0;
    return (total: total, totalPages: totalPages);
  }
}
