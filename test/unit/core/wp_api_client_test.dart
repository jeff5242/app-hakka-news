import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hakka_news/core/network/wp_api_client.dart';

void main() {
  group('WpApiClient.parsePagination', () {
    test('parses X-WP-Total and X-WP-TotalPages from headers', () {
      final response = Response(
        requestOptions: RequestOptions(path: '/posts'),
        headers: Headers.fromMap({
          'X-WP-Total': ['42'],
          'X-WP-TotalPages': ['5'],
        }),
      );

      final pagination = WpApiClient.parsePagination(response);

      expect(pagination.total, 42);
      expect(pagination.totalPages, 5);
    });

    test('returns 0 when headers are missing', () {
      final response = Response(
        requestOptions: RequestOptions(path: '/posts'),
      );

      final pagination = WpApiClient.parsePagination(response);

      expect(pagination.total, 0);
      expect(pagination.totalPages, 0);
    });

    test('returns 0 when headers have non-numeric values', () {
      final response = Response(
        requestOptions: RequestOptions(path: '/posts'),
        headers: Headers.fromMap({
          'X-WP-Total': ['abc'],
          'X-WP-TotalPages': [''],
        }),
      );

      final pagination = WpApiClient.parsePagination(response);

      expect(pagination.total, 0);
      expect(pagination.totalPages, 0);
    });
  });
}
