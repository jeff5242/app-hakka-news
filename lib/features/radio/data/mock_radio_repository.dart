import '../../../core/models/paginated_result.dart';
import '../domain/radio_category.dart';
import '../domain/radio_program.dart';
import 'radio_repository.dart';

class MockRadioRepository implements RadioRepository {
  static const _categories = [
    RadioCategory(id: 1, name: '只想聽音樂', coverUrl: 'https://picsum.photos/seed/radio1/400/400'),
    RadioCategory(id: 2, name: '客家文化', coverUrl: 'https://picsum.photos/seed/radio2/400/400'),
    RadioCategory(id: 3, name: '生活資訊', coverUrl: 'https://picsum.photos/seed/radio3/400/400'),
    RadioCategory(id: 4, name: '新聞時事', coverUrl: 'https://picsum.photos/seed/radio4/400/400'),
  ];

  static final _programTitles = [
    '客家老歌精選',
    '講客話時間',
    '客庄故事館',
    '客語新聞報報',
    '山歌好比春江水',
    '客家美食地圖',
    '義民祭典特輯',
    '客語童謠唱唱',
    '油桐花開時',
    '客家流行音樂榜',
  ];

  List<RadioProgram> _generatePrograms(int categoryId, int count) {
    return List.generate(count, (i) {
      final titleIdx = (categoryId * 3 + i) % _programTitles.length;
      return RadioProgram(
        id: categoryId * 100 + i + 1,
        title: '${_programTitles[titleIdx]} 第${i + 1}集',
        durationSec: 600 + (i * 180) % 2400,
        coverUrl: 'https://picsum.photos/seed/prog${categoryId}_$i/400/400',
        description: '本集精選客家經典內容，帶您深入了解客家文化的精髓。',
        publishedAt: DateTime.now().subtract(Duration(days: i)),
        // Public domain sample audio
        mp3Url: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-${(i % 16) + 1}.mp3',
      );
    });
  }

  @override
  Future<List<RadioCategory>> getCategories() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return _categories;
  }

  @override
  Future<PaginatedResult<RadioProgram>> getProgramsByCategory(
    int categoryId, {
    int page = 1,
    int pageSize = 20,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final all = _generatePrograms(categoryId, 15);
    final totalItems = all.length;
    final totalPages = (totalItems / pageSize).ceil();
    final start = (page - 1) * pageSize;
    final end = start + pageSize > totalItems ? totalItems : start + pageSize;
    final items = start < totalItems ? all.sublist(start, end) : <RadioProgram>[];

    return PaginatedResult(
      items: items,
      totalItems: totalItems,
      totalPages: totalPages,
      currentPage: page,
    );
  }

  @override
  Future<RadioProgram> getProgramDetail(int programId) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final catId = programId ~/ 100;
    final idx = (programId % 100) - 1;
    final programs = _generatePrograms(catId, 15);
    if (idx >= 0 && idx < programs.length) return programs[idx];
    return programs.first;
  }

  @override
  Future<Map<String, dynamic>?> getOnAirNow() async {
    return {
      'title': 'Mock ON AIR',
      'host': 'Mock Host',
    };
  }
}
