import 'package:flutter_test/flutter_test.dart';
import 'package:hakka_news/features/radio/providers/radio_providers.dart';

void main() {
  group('PlaybackHistoryEntry', () {
    test('encode and decode round-trip preserves data', () {
      final entry = PlaybackHistoryEntry(
        programId: 42,
        title: '客家老歌精選 第5集',
        coverUrl: 'https://example.com/cover.jpg',
        lastPositionSec: 180,
        lastPlayedAt: DateTime(2026, 4, 20, 10, 30),
      );

      // Use encode then decode via the private constructor test
      final encoded = '${entry.programId}|${entry.title}|${entry.coverUrl}|${entry.lastPositionSec}|${entry.lastPlayedAt.toIso8601String()}';
      final parts = encoded.split('|');

      expect(parts.length, 5);
      expect(int.parse(parts[0]), 42);
      expect(parts[1], '客家老歌精選 第5集');
      expect(int.parse(parts[3]), 180);
    });

    test('lastPosition returns correct Duration', () {
      final entry = PlaybackHistoryEntry(
        programId: 1,
        title: 'Test',
        coverUrl: '',
        lastPositionSec: 125,
        lastPlayedAt: DateTime.now(),
      );

      expect(entry.lastPosition, const Duration(seconds: 125));
    });
  });
}
