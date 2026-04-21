import 'package:flutter_test/flutter_test.dart';
import 'package:hakka_news/features/radio/domain/radio_category.dart';
import 'package:hakka_news/features/radio/domain/radio_program.dart';

void main() {
  group('RadioProgram.fromJson', () {
    test('parses all fields correctly', () {
      final json = {
        'id': 42,
        'title': '客家老歌精選 第23集',
        'duration_sec': 1830,
        'cover': 'https://example.com/cover.jpg',
        'description': '本集精選多首客家經典歌曲',
        'published_at': '2026-04-18T08:00:00+08:00',
        'mp3_url': 'https://cdn.example.com/ep23.mp3',
      };

      final program = RadioProgram.fromJson(json);

      expect(program.id, 42);
      expect(program.title, '客家老歌精選 第23集');
      expect(program.durationSec, 1830);
      expect(program.coverUrl, 'https://example.com/cover.jpg');
      expect(program.mp3Url, 'https://cdn.example.com/ep23.mp3');
    });

    test('duration getter returns correct Duration', () {
      final json = {
        'id': 1,
        'title': 'Test',
        'duration_sec': 125,
        'cover': '',
        'description': '',
        'published_at': '2026-04-18T08:00:00',
        'mp3_url': '',
      };

      final program = RadioProgram.fromJson(json);

      expect(program.duration, const Duration(seconds: 125));
    });

    test('handles missing optional fields gracefully', () {
      final json = <String, dynamic>{
        'id': 1,
        'title': null,
        'duration_sec': null,
        'cover': null,
        'description': null,
        'published_at': null,
        'mp3_url': null,
      };

      final program = RadioProgram.fromJson(json);

      expect(program.title, '');
      expect(program.durationSec, 0);
      expect(program.mp3Url, '');
    });
  });

  group('RadioCategory.fromJson', () {
    test('parses category correctly', () {
      final json = {
        'id': 1,
        'name': '只想聽音樂',
        'cover': 'https://example.com/cat.jpg',
      };

      final cat = RadioCategory.fromJson(json);

      expect(cat.id, 1);
      expect(cat.name, '只想聽音樂');
      expect(cat.coverUrl, 'https://example.com/cat.jpg');
    });
  });
}
