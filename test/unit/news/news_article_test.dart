import 'package:flutter_test/flutter_test.dart';
import 'package:hakka_news/features/news/domain/news_article.dart';

void main() {
  group('NewsArticle.fromWpJson', () {
    test('parses basic fields correctly', () {
      final json = _makeWpJson(
        id: 123,
        title: '測試標題',
        sticky: true,
      );
      final article = NewsArticle.fromWpJson(json);

      expect(article.id, 123);
      expect(article.title, '測試標題');
      expect(article.isSticky, true);
      expect(article.authorId, 1);
    });

    test('decodes HTML entities in title', () {
      final json = _makeWpJson(title: 'A &amp; B &#8211; C&#8217;s');
      final article = NewsArticle.fromWpJson(json);

      expect(article.title, 'A & B \u2013 C\u2019s');
    });

    test('strips HTML from excerpt', () {
      final json = _makeWpJson();
      json['excerpt'] = {'rendered': '<p>This is &amp; excerpt</p>'};
      final article = NewsArticle.fromWpJson(json);

      expect(article.excerpt, 'This is & excerpt');
    });

    test('extracts author name from _embedded', () {
      final json = _makeWpJson();
      final article = NewsArticle.fromWpJson(json);

      expect(article.authorName, '記者姓名');
    });

    test('extracts thumbnail URL from _embedded medium size', () {
      final json = _makeWpJson();
      final article = NewsArticle.fromWpJson(json);

      expect(article.thumbnailUrl, 'https://example.com/medium.jpg');
    });

    test('falls back to source_url when medium size missing', () {
      final json = _makeWpJson();
      // Remove sizes from media details
      final media =
          (json['_embedded']['wp:featuredmedia'] as List)[0]
              as Map<String, dynamic>;
      (media['media_details'] as Map<String, dynamic>).remove('sizes');

      final article = NewsArticle.fromWpJson(json);

      expect(article.thumbnailUrl, 'https://example.com/full.jpg');
    });

    test('thumbnailUrl is null when featured_media is 0 and no _embedded', () {
      final json = _makeWpJson();
      json['featured_media'] = 0;
      json.remove('_embedded');

      final article = NewsArticle.fromWpJson(json);

      expect(article.thumbnailUrl, isNull);
    });

    test('extracts category names from _embedded wp:term', () {
      final json = _makeWpJson();
      final article = NewsArticle.fromWpJson(json);

      expect(article.categoryNames, ['客庄', '生活']);
    });

    test('parses category IDs from categories array', () {
      final json = _makeWpJson();
      final article = NewsArticle.fromWpJson(json);

      expect(article.categoryIds, [5, 8]);
    });

    test('parses tag IDs from tags array', () {
      final json = _makeWpJson();
      final article = NewsArticle.fromWpJson(json);

      expect(article.tagIds, [10, 12]);
    });

    test('extracts TTS URL from meta', () {
      final json = _makeWpJson();
      json['meta'] = {'tts_mp3_url': 'https://example.com/tts.mp3'};
      final article = NewsArticle.fromWpJson(json);

      expect(article.ttsUrl, 'https://example.com/tts.mp3');
    });

    test('ttsUrl is null when meta tts_mp3_url is empty string', () {
      final json = _makeWpJson();
      json['meta'] = {'tts_mp3_url': ''};
      final article = NewsArticle.fromWpJson(json);

      expect(article.ttsUrl, isNull);
    });

    test('ttsUrl is null when meta is absent', () {
      final json = _makeWpJson();
      final article = NewsArticle.fromWpJson(json);

      expect(article.ttsUrl, isNull);
    });

    test('extracts TTS URL from tts-player div in content when meta absent',
        () {
      final json = _makeWpJson();
      json['content'] = {
        'rendered': '<p>內文</p>'
            '<div class="tts-player" '
            'data-url="https://hakkanews.tw/newsAudio/20260717120833-hrd071.mp3" '
            'style="display: none;"><div class="tts-player-inner"></div></div>',
      };
      final article = NewsArticle.fromWpJson(json);

      expect(
        article.ttsUrl,
        'https://hakkanews.tw/newsAudio/20260717120833-hrd071.mp3',
      );
    });

    test('extracts TTS URL from audio tag in content when meta absent', () {
      final json = _makeWpJson();
      json['content'] = {
        'rendered': '<p>內文</p>'
            '<audio src="https://hakkanews.tw/newsAudio/x.mp3" '
            'preload="none"></audio>',
      };
      final article = NewsArticle.fromWpJson(json);

      expect(article.ttsUrl, 'https://hakkanews.tw/newsAudio/x.mp3');
    });

    test('meta tts_mp3_url takes precedence over content tts-player', () {
      final json = _makeWpJson();
      json['meta'] = {'tts_mp3_url': 'https://example.com/meta.mp3'};
      json['content'] = {
        'rendered': '<div class="tts-player" '
            'data-url="https://hakkanews.tw/newsAudio/content.mp3"></div>',
      };
      final article = NewsArticle.fromWpJson(json);

      expect(article.ttsUrl, 'https://example.com/meta.mp3');
    });
  });
}

Map<String, dynamic> _makeWpJson({
  int id = 1,
  String title = '預設標題',
  bool sticky = false,
}) {
  return {
    'id': id,
    'title': {'rendered': title},
    'content': {'rendered': '<p>Content</p>'},
    'excerpt': {'rendered': '<p>Excerpt</p>'},
    'date': '2026-04-20T10:00:00',
    'modified': '2026-04-20T11:00:00',
    'author': 1,
    'featured_media': 100,
    'categories': [5, 8],
    'tags': [10, 12],
    'link': 'https://hakkanews.tw/post/1',
    'slug': 'test-post',
    'sticky': sticky,
    '_embedded': {
      'author': [
        {'name': '記者姓名'},
      ],
      'wp:featuredmedia': [
        {
          'source_url': 'https://example.com/full.jpg',
          'media_details': {
            'sizes': {
              'medium': {'source_url': 'https://example.com/medium.jpg'},
              'large': {'source_url': 'https://example.com/large.jpg'},
            },
          },
        },
      ],
      'wp:term': [
        [
          {'id': 5, 'name': '客庄'},
          {'id': 8, 'name': '生活'},
        ],
        [
          {'id': 10, 'name': '藝術'},
        ],
      ],
    },
  };
}
