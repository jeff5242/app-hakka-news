import '../../../core/models/paginated_result.dart';
import '../../../core/network/radio_api_client.dart';
import '../domain/radio_category.dart';
import '../domain/radio_program.dart';

abstract class RadioRepository {
  Future<List<RadioCategory>> getCategories();

  Future<PaginatedResult<RadioProgram>> getProgramsByCategory(
    int categoryId, {
    int page = 1,
    int pageSize = 20,
  });

  Future<RadioProgram> getProgramDetail(int programId);
}

class HakkaRadioRepository implements RadioRepository {
  HakkaRadioRepository({required this.client});

  final RadioApiClient client;

  @override
  Future<List<RadioCategory>> getCategories() async {
    final response = await client.dio.get<Map<String, dynamic>>(
      '/api/radio/categories',
    );
    final list = response.data!['categories'] as List<dynamic>;
    return list
        .map((e) => RadioCategory.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<PaginatedResult<RadioProgram>> getProgramsByCategory(
    int categoryId, {
    int page = 1,
    int pageSize = 20,
  }) async {
    final response = await client.dio.get<Map<String, dynamic>>(
      '/api/radio/categories/$categoryId/programs',
      queryParameters: {'page': page, 'page_size': pageSize},
    );
    final data = response.data!;
    final items = (data['items'] as List<dynamic>)
        .map((e) => RadioProgram.fromJson(e as Map<String, dynamic>))
        .toList();
    return PaginatedResult(
      items: items,
      totalItems: data['total'] as int? ?? items.length,
      totalPages: data['total_pages'] as int? ?? 1,
      currentPage: page,
    );
  }

  @override
  Future<RadioProgram> getProgramDetail(int programId) async {
    final response = await client.dio.get<Map<String, dynamic>>(
      '/api/radio/programs/$programId',
    );
    return RadioProgram.fromJson(response.data!);
  }
}
