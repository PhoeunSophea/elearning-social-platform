class PostFeedItem {
  final int id;
  final int userId;
  final String userName;
  final String? firstName;
  final String? lastName;
  final String? content;
  final String? avatarUrl;
  final String? videoUrl;   
  final List<String> images;
  final int viewCount;
  final int reactionCount;
  final String? myReaction;
  final int commentCount;
  final int shareCount;
  final PostFeedItem? sharedPost;
  final bool isFollowing;
  final DateTime createdAt;

  PostFeedItem({
    required this.id,
    required this.userId,
    required this.userName,
    this.firstName,
    this.lastName,
    this.content,
    this.avatarUrl,
    this.videoUrl,     
    required this.images,
    required this.viewCount,
    required this.reactionCount,
    this.myReaction,
    required this.commentCount,
    this.shareCount = 0,
    this.sharedPost,
    this.isFollowing = false,
    required this.createdAt,
  });

  String get displayName {
    final full = [firstName, lastName]
        .where((s) => s != null && s.trim().isNotEmpty)
        .join(' ');
    return full.isNotEmpty ? full : userName;
  }

  factory PostFeedItem.fromJson(Map<String, dynamic> json) {
    return PostFeedItem(
      id: json['id'],
      userId: json['user_id'],
      userName: json['user_name'],
      firstName: json['first_name'],
      lastName: json['last_name'],
      content: json['content'],
      avatarUrl: json['avatar_url'],
      videoUrl: json['video_url'],
      images: List<String>.from(json['images'] ?? []),
      viewCount: json['view_count'] ?? 0,
      reactionCount: json['reaction_count'] ?? 0,
      myReaction: json['my_reaction'],
      commentCount: json['comment_count'] ?? 0,
      shareCount: json['share_count'] ?? 0,
      sharedPost: json['shared_post'] != null
          ? PostFeedItem.fromJson(json['shared_post'])
          : null,
      isFollowing: json['is_following'] ?? false,
      createdAt: _parseLocalTimestamp(json['created_at']),
    );
  }

  static DateTime _parseLocalTimestamp(dynamic value) {
    if (value == null) return DateTime.now();
    return DateTime.parse(value.toString()).toLocal();
  }
}