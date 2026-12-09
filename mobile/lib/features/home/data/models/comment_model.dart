class Comment {
  final int id;
  final int postId;
  final int userId;
  final String userName;
  final String? firstName;
  final String? lastName;
  final String? avatarUrl;
  final int? parentId;
  final String content;
  final DateTime createdAt;
  final int reactionCount;   // ➕ ថ្មី
  final bool myReaction;     // ➕ ថ្មី
  final List<Comment> replies;

  Comment({
    required this.id,
    required this.postId,
    required this.userId,
    required this.userName,
    this.firstName,
    this.lastName,
    this.avatarUrl,
    this.parentId,
    required this.content,
    required this.createdAt,
    this.reactionCount = 0,
    this.myReaction = false,
    this.replies = const [],
  });

  String get displayName {
    final full = [firstName, lastName]
        .where((s) => s != null && s.trim().isNotEmpty)
        .join(' ');
    return full.isNotEmpty ? full : userName;
  }

  // ➕ copyWith សម្រាប់ optimistic update
  Comment copyWith({int? reactionCount, bool? myReaction}) {
    return Comment(
      id: id,
      postId: postId,
      userId: userId,
      userName: userName,
      firstName: firstName,
      lastName: lastName,
      avatarUrl: avatarUrl,
      parentId: parentId,
      content: content,
      createdAt: createdAt,
      reactionCount: reactionCount ?? this.reactionCount,
      myReaction: myReaction ?? this.myReaction,
      replies: replies,
    );
  }

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: json['id'],
      postId: json['post_id'],
      userId: json['user_id'],
      userName: json['user_name'],
      firstName: json['first_name'],
      lastName: json['last_name'],
      avatarUrl: json['avatar_url'],
      parentId: json['parent_id'],
      content: json['content'] ?? '',
      createdAt: _parseLocalTimestamp(json['created_at']),
      reactionCount: json['reaction_count'] ?? 0,   // ➕ ថ្មី
      myReaction: json['my_reaction'] ?? false,       // ➕ ថ្មី
      replies: json['replies'] != null
          ? (json['replies'] as List).map((r) => Comment.fromJson(r)).toList()
          : [],
    );
  }

  static DateTime _parseLocalTimestamp(dynamic value) {
    if (value == null) return DateTime.now();
    final raw = value.toString();
    final parsed = DateTime.parse(raw);
    return parsed.isUtc ? parsed.toLocal() : parsed;
  }
}