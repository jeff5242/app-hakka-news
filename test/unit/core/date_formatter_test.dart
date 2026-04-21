import 'package:flutter_test/flutter_test.dart';
import 'package:hakka_news/core/utils/date_formatter.dart';

void main() {
  group('DateFormatter.relativeTime', () {
    final now = DateTime(2026, 4, 21, 12, 0, 0);

    test('returns 剛剛 for less than 1 minute ago', () {
      final date = now.subtract(const Duration(seconds: 30));
      expect(DateFormatter.relativeTime(date, now: now), '剛剛');
    });

    test('returns X分鐘前 for less than 1 hour', () {
      final date = now.subtract(const Duration(minutes: 5));
      expect(DateFormatter.relativeTime(date, now: now), '5分鐘前');
    });

    test('returns 59分鐘前 for 59 minutes', () {
      final date = now.subtract(const Duration(minutes: 59));
      expect(DateFormatter.relativeTime(date, now: now), '59分鐘前');
    });

    test('returns X小時前 for less than 24 hours', () {
      final date = now.subtract(const Duration(hours: 3));
      expect(DateFormatter.relativeTime(date, now: now), '3小時前');
    });

    test('returns X天前 for less than 7 days', () {
      final date = now.subtract(const Duration(days: 2));
      expect(DateFormatter.relativeTime(date, now: now), '2天前');
    });

    test('returns M月D日 for 7 days or more', () {
      final date = now.subtract(const Duration(days: 10));
      expect(DateFormatter.relativeTime(date, now: now), '4月11日');
    });

    test('returns M月D日 for future dates', () {
      final date = now.add(const Duration(days: 1));
      expect(DateFormatter.relativeTime(date, now: now), '4月22日');
    });
  });

  group('DateFormatter.fullDate', () {
    test('formats full date correctly', () {
      final date = DateTime(2026, 4, 20);
      expect(DateFormatter.fullDate(date), '2026年4月20日');
    });
  });
}
