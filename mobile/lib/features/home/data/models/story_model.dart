class StoryItem {
  final int id;
  final String imageUrl;
  final DateTime createdAt;
  final int likeCount;
  final bool liked;
  final bool saved;

  StoryItem({
    required this.id,
    required this.imageUrl,
    required this.createdAt,
    this.likeCount = 0,
    this.liked = false,
    this.saved = false,
  });

  factory StoryItem.fromJson(Map<String, dynamic> json) {
    return StoryItem(
      id: json['id'],
      imageUrl: json['image_url'],
      createdAt: _parseLocalTimestamp(json['created_at']),
      likeCount: (json['like_count'] as num?)?.toInt() ?? 0,
      liked: json['liked'] == true,
      saved: json['saved'] == true,
    );
  }

  static DateTime _parseLocalTimestamp(dynamic value) {
    if (value == null) return DateTime.now();
    return DateTime.parse(value.toString()).toLocal();
  }
}

class StoryGroup {
  final int userId;
  final String userName;
  final String? firstName;
  final String? lastName;
  final String? avatarUrl;
  final List<StoryItem> stories;

  StoryGroup({
    required this.userId,
    required this.userName,
    this.firstName,
    this.lastName,
    this.avatarUrl,
    required this.stories,
  });

  String get displayName {
    final full = [
      firstName,
      lastName,
    ].where((s) => s != null && s.trim().isNotEmpty).join(' ');
    return full.isNotEmpty ? full : userName;
  }

  factory StoryGroup.fromJson(Map<String, dynamic> json) {
    return StoryGroup(
      userId: json['user_id'],
      userName: json['user_name'],
      firstName: json['first_name'],
      lastName: json['last_name'],
      avatarUrl: json['avatar_url'],
      stories: (json['stories'] as List? ?? [])
          .map((s) => StoryItem.fromJson(s))
          .toList(),
    );
  }
}
