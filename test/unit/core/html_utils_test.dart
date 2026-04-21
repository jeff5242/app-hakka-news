import 'package:flutter_test/flutter_test.dart';
import 'package:hakka_news/core/utils/html_utils.dart';

void main() {
  group('HtmlUtils.decodeEntities', () {
    test('decodes &amp; to &', () {
      expect(HtmlUtils.decodeEntities('A &amp; B'), 'A & B');
    });

    test('decodes &#8217; to right single quote', () {
      expect(HtmlUtils.decodeEntities('It&#8217;s'), 'It\u2019s');
    });

    test('decodes &#038; to &', () {
      expect(HtmlUtils.decodeEntities('A &#038; B'), 'A & B');
    });

    test('decodes &lt; and &gt;', () {
      expect(HtmlUtils.decodeEntities('&lt;p&gt;'), '<p>');
    });

    test('decodes &quot;', () {
      expect(HtmlUtils.decodeEntities('&quot;hello&quot;'), '"hello"');
    });

    test('decodes &nbsp; to space', () {
      expect(HtmlUtils.decodeEntities('a&nbsp;b'), 'a b');
    });

    test('decodes hex entities &#x2019;', () {
      expect(HtmlUtils.decodeEntities('&#x2019;'), '\u2019');
    });

    test('handles multiple entities in one string', () {
      expect(
        HtmlUtils.decodeEntities('A &amp; B &#8211; C'),
        'A & B \u2013 C',
      );
    });

    test('returns input unchanged if no entities', () {
      expect(HtmlUtils.decodeEntities('hello world'), 'hello world');
    });
  });

  group('HtmlUtils.stripTags', () {
    test('removes HTML tags and decodes entities', () {
      expect(
        HtmlUtils.stripTags('<p>Hello &amp; world</p>'),
        'Hello & world',
      );
    });

    test('handles nested tags', () {
      expect(
        HtmlUtils.stripTags('<div><p><strong>Bold</strong></p></div>'),
        'Bold',
      );
    });

    test('handles empty string', () {
      expect(HtmlUtils.stripTags(''), '');
    });
  });
}
