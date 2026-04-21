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
  });

  final int id;
  final String title;
  final int durationSec;
  final String coverUrl;
  final String description;
  final DateTime publishedAt;
  final String mp3Url;

  Duration get duration => Duration(seconds: durationSec);

  factory RadioProgram.fromJson(Map<String, dynamic> json) {
    return RadioProgram(
      id: json['id'] as int,
      title: json['title'] as String? ?? '',
      durationSec: json['duration_sec'] as int? ?? 0,
      coverUrl: json['cover'] as String? ?? '',
      description: json['description'] as String? ?? '',
      publishedAt:
          DateTime.tryParse(json['published_at'] as String? ?? '') ??
              DateTime.now(),
      mp3Url: json['mp3_url'] as String? ?? '',
    );
  }
}
