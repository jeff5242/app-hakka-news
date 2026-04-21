import 'package:flutter_test/flutter_test.dart';
import 'package:hakka_news/core/utils/duration_formatter.dart';

void main() {
  group('DurationFormatter.format', () {
    test('formats 0 seconds as 00:00', () {
      expect(DurationFormatter.format(Duration.zero), '00:00');
    });

    test('formats 5 seconds as 00:05', () {
      expect(
        DurationFormatter.format(const Duration(seconds: 5)),
        '00:05',
      );
    });

    test('formats 65 seconds as 01:05', () {
      expect(
        DurationFormatter.format(const Duration(seconds: 65)),
        '01:05',
      );
    });

    test('formats 3600 seconds as 1:00:00', () {
      expect(
        DurationFormatter.format(const Duration(seconds: 3600)),
        '1:00:00',
      );
    });

    test('formats 3661 seconds as 1:01:01', () {
      expect(
        DurationFormatter.format(const Duration(seconds: 3661)),
        '1:01:01',
      );
    });
  });

  group('DurationFormatter.fromSeconds', () {
    test('formats from int seconds correctly', () {
      expect(DurationFormatter.fromSeconds(125), '02:05');
    });
  });
}
