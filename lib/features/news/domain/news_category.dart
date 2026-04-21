/// WordPress category model.
class NewsCategory {
  const NewsCategory({
    required this.id,
    required this.name,
    required this.slug,
    this.description = '',
    this.parentId = 0,
    this.count = 0,
  });

  final int id;
  final String name;
  final String slug;
  final String description;
  final int parentId;
  final int count;

  factory NewsCategory.fromJson(Map<String, dynamic> json) {
    return NewsCategory(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      description: json['description'] as String? ?? '',
      parentId: json['parent'] as int? ?? 0,
      count: json['count'] as int? ?? 0,
    );
  }
}
