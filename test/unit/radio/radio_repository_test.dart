import 'package:flutter_test/flutter_test.dart';
import 'package:hakka_news/features/radio/data/mock_radio_repository.dart';
import 'package:hakka_news/features/radio/data/radio_repository.dart';

void main() {
  late RadioRepository repository;

  setUp(() {
    repository = MockRadioRepository();
  });

  group('MockRadioRepository.getCategories', () {
    test('returns non-empty list', () async {
      final categories = await repository.getCategories();

      expect(categories, isNotEmpty);
      expect(categories.length, 4);
    });

    test('each category has name and cover', () async {
      final categories = await repository.getCategories();

      for (final cat in categories) {
        expect(cat.name, isNotEmpty);
        expect(cat.coverUrl, isNotEmpty);
      }
    });
  });

  group('MockRadioRepository.getProgramsByCategory', () {
    test('returns paginated programs', () async {
      final result = await repository.getProgramsByCategory(1);

      expect(result.items, isNotEmpty);
      expect(result.currentPage, 1);
    });

    test('each program has mp3Url', () async {
      final result = await repository.getProgramsByCategory(1);

      for (final program in result.items) {
        expect(program.mp3Url, isNotEmpty);
      }
    });

    test('each program has positive duration', () async {
      final result = await repository.getProgramsByCategory(1);

      for (final program in result.items) {
        expect(program.durationSec, greaterThan(0));
      }
    });

    test('different categories produce different program IDs', () async {
      final r1 = await repository.getProgramsByCategory(1);
      final r2 = await repository.getProgramsByCategory(2);

      final ids1 = r1.items.map((p) => p.id).toSet();
      final ids2 = r2.items.map((p) => p.id).toSet();

      expect(ids1.intersection(ids2), isEmpty);
    });
  });

  group('MockRadioRepository.getProgramDetail', () {
    test('returns program with matching ID', () async {
      final program = await repository.getProgramDetail(101);

      expect(program.id, 101);
      expect(program.title, isNotEmpty);
    });
  });
}
