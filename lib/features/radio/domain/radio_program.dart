import '../../../core/utils/html_utils.dart';
import 'radio_episode.dart';

/// 講客廣播節目.
class RadioProgram {
  const RadioProgram({
    required this.id,
    required this.title,
    required this.durationSec,
    required this.coverUrl,
    required this.description,
    required this.publishedAt,
    required this.mp3Url,
    this.episodes = const [],
  });

  final int id;
  final String title;
  final int durationSec;
  final String coverUrl;
  final String description;
  final DateTime publishedAt;
  final String mp3Url;
  final List<RadioEpisode> episodes;

  Duration get duration => Duration(seconds: durationSec);

  factory RadioProgram.fromJson(Map<String, dynamic> json) {
    return RadioProgram(
      id: json['id'] as int,
      title: (json['title'] ?? json['name']) as String? ?? '',
      durationSec: json['duration_sec'] as int? ?? 0,
      coverUrl: (json['cover'] ?? (json['images'] is List && (json['images'] as List).isNotEmpty ? (json['images'] as List).first : '')) as String? ?? '',
      description: HtmlUtils.stripTags(
        (json['description'] ?? json['brief']) as String? ?? '',
      ),
      publishedAt:
          DateTime.tryParse(json['published_at'] as String? ?? '') ??
              DateTime.now(),
      mp3Url: json['mp3_url'] as String? ?? '',
      episodes: (json['audioList'] as List<dynamic>?)
              ?.map((e) => RadioEpisode.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }
}
