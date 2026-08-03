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
  Future<Map<String, dynamic>?> getOnAirNow();
}

class HakkaRadioRepository implements RadioRepository {
  HakkaRadioRepository({required this.client});

  final RadioApiClient client;
  List<Map<String, dynamic>>? _cachedIndex;

  Future<List<Map<String, dynamic>>> _fetchIndex() async {
    if (_cachedIndex != null) return _cachedIndex!;
    final response = await client.dio.get<List<dynamic>>('/api/program/index');
    _cachedIndex = response.data!.cast<Map<String, dynamic>>();
    return _cachedIndex!;
  }

  @override
  Future<List<RadioCategory>> getCategories() async {
    final index = await _fetchIndex();
    final categoriesMap = <int, RadioCategory>{};
    for (final prog in index) {
      final accents = prog['Accent'] as List<dynamic>? ?? [];
      for (final a in accents) {
        final mapA = a as Map<String, dynamic>;
        final id = mapA['id'] as int;
        final name = mapA['name'] as String;
        if (!categoriesMap.containsKey(id)) {
          final images = prog['images'] as List<dynamic>? ?? [];
          final coverUrl = images.isNotEmpty ? images.first.toString() : '';
          categoriesMap[id] = RadioCategory(id: id, name: name, coverUrl: coverUrl);
        }
      }
    }
    return categoriesMap.values.toList();
  }

  @override
  Future<PaginatedResult<RadioProgram>> getProgramsByCategory(
    int categoryId, {
    int page = 1,
    int pageSize = 20,
  }) async {
    final index = await _fetchIndex();
    final filtered = index.where((prog) {
      final accents = prog['Accent'] as List<dynamic>? ?? [];
      return accents.any((a) => (a as Map<String, dynamic>)['id'] == categoryId);
    }).toList();
    
    final start = (page - 1) * pageSize;
    final end = (start + pageSize) > filtered.length ? filtered.length : (start + pageSize);
    final items = start < filtered.length 
        ? filtered.sublist(start, end).map((e) => RadioProgram.fromJson(e)).toList()
        : <RadioProgram>[];
        
    return PaginatedResult(
      items: items,
      totalItems: filtered.length,
      totalPages: (filtered.length / pageSize).ceil(),
      currentPage: page,
    );
  }

  @override
  Future<RadioProgram> getProgramDetail(int programId) async {
    final response = await client.dio.get<Map<String, dynamic>>(
      '/api/program/view',
      queryParameters: {'id': programId},
    );
    final viewData = response.data!;
    
    final audioResponse = await client.dio.get<List<dynamic>>(
      '/api/program/audioList',
      queryParameters: {'program_id': programId},
    );
    
    viewData['audioList'] = audioResponse.data;
    return RadioProgram.fromJson(viewData);
  }

  @override
  Future<Map<String, dynamic>?> getOnAirNow() async {
    try {
      final response = await client.dio.get<Map<String, dynamic>>('/api/onair/now');
      return response.data;
    } catch (_) {
      return null;
    }
  }
}
