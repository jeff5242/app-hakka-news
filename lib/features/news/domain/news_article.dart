import '../../../core/utils/html_utils.dart';

/// News article model parsed from WordPress REST API response.
class NewsArticle {
  const NewsArticle({
    required this.id,
    required this.title,
    required this.content,
    required this.excerpt,
    required this.publishedAt,
    required this.modifiedAt,
    required this.authorId,
    this.authorName,
    this.thumbnailUrl,
    this.categoryIds = const [],
    this.categoryNames = const [],
    this.tagIds = const [],
    required this.webUrl,
    this.ttsUrl,
    this.videoUrl,
    this.format = 'standard',
    this.isSticky = false,
  });

  final int id;
  final String title;
  final String content; // raw HTML
  final String excerpt; // plain text
  final DateTime publishedAt;
  final DateTime modifiedAt;
  final int authorId;
  final String? authorName;
  final String? thumbnailUrl;
  final List<int> categoryIds;
  final List<String> categoryNames;
  final List<int> tagIds;
  final String webUrl;
  final String? ttsUrl;
  final String? videoUrl; // YouTube or video embed URL extracted from content
  final String format; // WP post format: standard, video, audio, etc.
  final bool isSticky;

  bool get hasVideo => videoUrl != null;

  /// Parse from WP REST API JSON with `_embed` data.
  factory NewsArticle.fromWpJson(Map<String, dynamic> json) {
    // Title — decode HTML entities
    final rawTitle =
        (json['title'] as Map<String, dynamic>?)?['rendered'] as String? ?? '';
    final title = HtmlUtils.decodeEntities(rawTitle);

    // Content
    final content =
        (json['content'] as Map<String, dynamic>?)?['rendered'] as String? ??
            '';

    // Excerpt — strip HTML tags for plain text
    final rawExcerpt =
        (json['excerpt'] as Map<String, dynamic>?)?['rendered'] as String? ??
            '';
    final excerpt = HtmlUtils.stripTags(rawExcerpt);

    // Author from _embedded
    String? authorName;
    final embedded = json['_embedded'] as Map<String, dynamic>?;
    if (embedded != null) {
      final authors = embedded['author'] as List<dynamic>?;
      if (authors != null && authors.isNotEmpty) {
        authorName =
            (authors[0] as Map<String, dynamic>)['name'] as String?;
      }
    }

    // Featured image from _embedded
    String? thumbnailUrl;
    if (embedded != null) {
      final media = embedded['wp:featuredmedia'] as List<dynamic>?;
      if (media != null && media.isNotEmpty) {
        final mediaItem = media[0] as Map<String, dynamic>;
        // Try medium size first, fallback to source_url
        final mediaDetails =
            mediaItem['media_details'] as Map<String, dynamic>?;
        if (mediaDetails != null) {
          final sizes = mediaDetails['sizes'] as Map<String, dynamic>?;
          if (sizes != null) {
            final medium = sizes['medium'] as Map<String, dynamic>?;
            thumbnailUrl = medium?['source_url'] as String?;
          }
        }
        thumbnailUrl ??= mediaItem['source_url'] as String?;
      }
    }

    // Categories from _embedded
    final categoryNames = <String>[];
    if (embedded != null) {
      final terms = embedded['wp:term'] as List<dynamic>?;
      if (terms != null && terms.isNotEmpty) {
        final cats = terms[0] as List<dynamic>;
        for (final cat in cats) {
          final name = (cat as Map<String, dynamic>)['name'] as String?;
          if (name != null) {
            categoryNames.add(name);
          }
        }
      }
    }

    // Category IDs
    final categoryIds = (json['categories'] as List<dynamic>?)
            ?.map((e) => e as int)
            .toList() ??
        [];

    // Tag IDs
    final tagIds =
        (json['tags'] as List<dynamic>?)?.map((e) => e as int).toList() ?? [];

    // TTS URL from meta
    String? ttsUrl;
    final meta = json['meta'] as Map<String, dynamic>?;
    if (meta != null) {
      ttsUrl = meta['tts_mp3_url'] as String?;
      if (ttsUrl != null && ttsUrl.isEmpty) {
        ttsUrl = null;
      }
    }

    // hakkanews.tw does not expose tts_mp3_url via REST meta; the site's TTS
    // plugin injects the audio URL into the rendered content instead.
    ttsUrl ??= _extractTtsUrl(content);

    // Extract video URL from content (YouTube embed or iframe)
    String? videoUrl = _extractVideoUrl(content);
    if (videoUrl == null && json['type'] == 'video') {
      videoUrl = json['link'] as String?;
    }

    return NewsArticle(
      id: json['id'] as int,
      title: title,
      content: content,
      excerpt: excerpt,
      publishedAt:
          DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
      modifiedAt: DateTime.tryParse(json['modified'] as String? ?? '') ??
          DateTime.now(),
      authorId: json['author'] as int? ?? 0,
      authorName: authorName,
      thumbnailUrl: thumbnailUrl,
      categoryIds: categoryIds,
      categoryNames: categoryNames,
      tagIds: tagIds,
      webUrl: json['link'] as String? ?? '',
      ttsUrl: ttsUrl,
      videoUrl: videoUrl,
      format: json['format'] as String? ?? 'standard',
      isSticky: json['sticky'] as bool? ?? false,
    );
  }

  /// Extracts the TTS audio URL injected in content HTML.
  ///
  /// Matches `<div class="tts-player" data-url="…/newsAudio/xxx.mp3">` first,
  /// then falls back to a plain `<audio src="…">` tag.
  static String? _extractTtsUrl(String html) {
    final playerMatch = RegExp(
      r"""class=["']tts-player["'][^>]*data-url=["']([^"']+\.mp3[^"']*)["']""",
    ).firstMatch(html);
    if (playerMatch != null) {
      return playerMatch.group(1);
    }

    final audioMatch = RegExp(
      r"""<audio[^>]+src=["']([^"']+\.mp3[^"']*)["']""",
    ).firstMatch(html);
    return audioMatch?.group(1);
  }

  /// Extracts YouTube or video URL from HTML content.
  static String? _extractVideoUrl(String html) {
    // YouTube iframe: src="https://www.youtube.com/embed/VIDEO_ID"
    final iframeMatch = RegExp(
      r"""src=["']?(https?://(?:www\.)?youtube\.com/embed/[^"'?\s]+)""",
    ).firstMatch(html);
    if (iframeMatch != null) {
      return iframeMatch.group(1);
    }

    // YouTube watch URL in content
    final watchMatch = RegExp(
      r"""(https?://(?:www\.)?youtube\.com/watch\?v=[^"'<\s]+)""",
    ).firstMatch(html);
    if (watchMatch != null) {
      return watchMatch.group(1);
    }

    // youtu.be short URL
    final shortMatch = RegExp(
      r"""(https?://youtu\.be/[^"'<\s]+)""",
    ).firstMatch(html);
    if (shortMatch != null) {
      return shortMatch.group(1);
    }

    return null;
  }

  /// Converts any YouTube URL to embed format for iframe display.
  String? get youtubeEmbedUrl {
    final url = videoUrl;
    if (url == null) return null;

    // Already embed format
    if (url.contains('/embed/')) return url;

    // Watch URL → embed
    final watchMatch = RegExp(r'[?&]v=([^&]+)').firstMatch(url);
    if (watchMatch != null) {
      return 'https://www.youtube.com/embed/${watchMatch.group(1)}';
    }

    // youtu.be → embed
    final shortMatch = RegExp(r'youtu\.be/([^?]+)').firstMatch(url);
    if (shortMatch != null) {
      return 'https://www.youtube.com/embed/${shortMatch.group(1)}';
    }

    // Shorts → embed
    final shortsMatch = RegExp(r'youtube\.com/shorts/([^?&]+)').firstMatch(url);
    if (shortsMatch != null) {
      return 'https://www.youtube.com/embed/${shortsMatch.group(1)}';
    }

    return url;
  }
}
