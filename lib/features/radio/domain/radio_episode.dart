import 'radio_program.dart';

class RadioEpisode {
  const RadioEpisode({
    required this.id,
    required this.programId,
    required this.title,
    required this.imageUrl,
    required this.mp3Url,
    required this.fileDatetime,
    required this.dj,
    required this.brief,
  });

  final String id;
  final String programId;
  final String title;
  final String imageUrl;
  final String mp3Url;
  final String fileDatetime;
  final String dj;
  final String brief;

  factory RadioEpisode.fromJson(Map<String, dynamic> json) {
    return RadioEpisode(
      id: json['id']?.toString() ?? '',
      programId: json['program_id']?.toString() ?? '',
      title: json['name'] as String? ?? '',
      imageUrl: json['image'] as String? ?? '',
      mp3Url: json['file'] as String? ?? '',
      fileDatetime: json['file_datetime'] as String? ?? '',
      // API 的 Dj 可能是 null、字串或 {"name": "..."} 物件
      dj: switch (json['Dj']) {
        final String s => s,
        {'name': final String n} => n,
        _ => '',
      },
      brief: json['brief'] as String? ?? '',
    );
  }

  RadioProgram toProgram() {
    return RadioProgram(
      id: int.tryParse(id) ?? 0,
      title: title,
      durationSec: 0,
      coverUrl: imageUrl,
      description: brief,
      publishedAt: DateTime.tryParse(fileDatetime) ?? DateTime.now(),
      mp3Url: mp3Url,
    );
  }
}
