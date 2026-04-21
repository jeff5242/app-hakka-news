/// 投票議題.
class Poll {
  const Poll({
    required this.id,
    required this.title,
    required this.category,
    required this.options,
    required this.totalVotes,
    required this.status,
    required this.expiresAt,
    required this.createdAt,
    this.description,
    this.votedByUser,
  });

  final int id;
  final String title;
  final String category;
  final String? description;
  final List<PollOption> options;
  final int totalVotes;
  final String status; // "active" or "closed"
  final DateTime expiresAt;
  final DateTime createdAt;
  final int? votedByUser; // option ID the user voted for, null if not voted

  bool get isActive => status == 'active';
  bool get hasVoted => votedByUser != null;

  factory Poll.fromJson(Map<String, dynamic> json) {
    final optionsList = (json['options'] as List<dynamic>?)
            ?.map(
              (e) => PollOption.fromJson(e as Map<String, dynamic>),
            )
            .toList() ??
        [];

    return Poll(
      id: json['id'] as int,
      title: json['title'] as String? ?? '',
      category: json['category'] as String? ?? '',
      description: json['description'] as String?,
      options: optionsList,
      totalVotes: json['total_votes'] as int? ?? 0,
      status: json['status'] as String? ?? 'active',
      expiresAt:
          DateTime.tryParse(json['expires_at'] as String? ?? '') ??
              DateTime.now(),
      createdAt:
          DateTime.tryParse(json['created_at'] as String? ?? '') ??
              DateTime.now(),
      votedByUser: json['voted_by_user'] as int?,
    );
  }
}

/// 投票選項.
class PollOption {
  const PollOption({
    required this.id,
    required this.text,
    this.votes = 0,
    this.percentage = 0,
  });

  final int id;
  final String text;
  final int votes;
  final double percentage;

  factory PollOption.fromJson(Map<String, dynamic> json) {
    return PollOption(
      id: json['id'] as int,
      text: json['text'] as String? ?? '',
      votes: json['votes'] as int? ?? 0,
      percentage: (json['percentage'] as num?)?.toDouble() ?? 0,
    );
  }
}
