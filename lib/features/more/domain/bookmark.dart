/// 收藏的文章.
class Bookmark {
  const Bookmark({
    required this.id,
    required this.userId,
    required this.postId,
    required this.postTitle,
    required this.postExcerpt,
    this.postThumbnail,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final int postId;
  final String postTitle;
  final String postExcerpt;
  final String? postThumbnail;
  final DateTime createdAt;

  factory Bookmark.fromJson(Map<String, dynamic> json) {
    return Bookmark(
      id: json['id'] as String,
      userId: json['user_id'] as String? ?? '',
      postId: json['post_id'] as int,
      postTitle: json['post_title'] as String? ?? '',
      postExcerpt: json['post_excerpt'] as String? ?? '',
      postThumbnail: json['post_thumbnail'] as String?,
      createdAt:
          DateTime.tryParse(json['created_at'] as String? ?? '') ??
              DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'post_id': postId,
        'post_title': postTitle,
        'post_excerpt': postExcerpt,
        'post_thumbnail': postThumbnail,
        'created_at': createdAt.toIso8601String(),
      };
}
