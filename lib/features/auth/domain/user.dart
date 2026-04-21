/// App user model.
class User {
  const User({
    required this.id,
    required this.provider,
    required this.providerId,
    required this.nickname,
    this.avatarUrl,
    this.email,
    this.isNewUser = false,
  });

  final String id;
  final String provider; // "line" or "google"
  final String providerId;
  final String nickname;
  final String? avatarUrl;
  final String? email;
  final bool isNewUser;

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      provider: json['provider'] as String? ?? '',
      providerId: json['provider_id'] as String? ?? '',
      nickname: json['nickname'] as String? ?? '',
      avatarUrl: json['avatar_url'] as String?,
      email: json['email'] as String?,
      isNewUser: json['is_new_user'] as bool? ?? false,
    );
  }
}
