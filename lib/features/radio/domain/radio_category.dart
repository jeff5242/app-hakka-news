/// 講客廣播節目分類.
class RadioCategory {
  const RadioCategory({
    required this.id,
    required this.name,
    required this.coverUrl,
  });

  final int id;
  final String name;
  final String coverUrl;

  factory RadioCategory.fromJson(Map<String, dynamic> json) {
    return RadioCategory(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      coverUrl: json['cover'] as String? ?? '',
    );
  }
}
