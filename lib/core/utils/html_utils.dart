/// Utilities for handling HTML content from WordPress REST API.
class HtmlUtils {
  HtmlUtils._();

  /// Common HTML entities found in WP REST API responses.
  static const _entities = <String, String>{
    '&amp;': '&',
    '&lt;': '<',
    '&gt;': '>',
    '&quot;': '"',
    '&#039;': "'",
    '&#8216;': '\u2018', // '
    '&#8217;': '\u2019', // '
    '&#8220;': '\u201C', // "
    '&#8221;': '\u201D', // "
    '&#8211;': '\u2013', // –
    '&#8212;': '\u2014', // —
    '&#8230;': '\u2026', // …
    '&#038;': '&',
    '&nbsp;': ' ',
    '&#160;': ' ',
  };

  /// Decodes HTML entities in a string.
  ///
  /// Handles both named entities (e.g. `&amp;`) and numeric entities
  /// (e.g. `&#8217;`, `&#x2019;`).
  static String decodeEntities(String input) {
    var result = input;

    // Replace known named/numeric entities
    for (final entry in _entities.entries) {
      result = result.replaceAll(entry.key, entry.value);
    }

    // Handle remaining decimal numeric entities: &#NNN;
    result = result.replaceAllMapped(
      RegExp(r'&#(\d+);'),
      (match) {
        final code = int.tryParse(match.group(1)!);
        if (code != null) {
          return String.fromCharCode(code);
        }
        return match.group(0)!;
      },
    );

    // Handle hex numeric entities: &#xHHH;
    result = result.replaceAllMapped(
      RegExp(r'&#x([0-9a-fA-F]+);'),
      (match) {
        final code = int.tryParse(match.group(1)!, radix: 16);
        if (code != null) {
          return String.fromCharCode(code);
        }
        return match.group(0)!;
      },
    );

    return result;
  }

  /// Strips all HTML tags from a string, returning plain text.
  static String stripTags(String html) {
    return decodeEntities(
      html.replaceAll(RegExp(r'<[^>]*>'), '').trim(),
    );
  }
}
