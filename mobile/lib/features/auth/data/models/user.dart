// Matches the API's user profile response (tbl_users, minus password).
class User {
  User({
    required this.id,
    required this.userName,
    this.firstName,
    this.lastName,
    this.email,
    this.avatarUrl,
    this.coverUrl,
  });

  final int id;
  final String userName;
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? avatarUrl;
  final String? coverUrl;

  // What to show as the display name — falls back to username if no name set.
  String get displayName {
    final full = [
      firstName,
      lastName,
    ].where((s) => s != null && s.trim().isNotEmpty).join(' ');
    return full.isNotEmpty ? full : userName;
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      userName: json['user_name'] as String? ?? '',
      firstName: json['first_name'] as String?,
      lastName: json['last_name'] as String?,
      email: json['email'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      coverUrl: json['cover_url'] as String?,
    );
  }
}

class UserStats {
  UserStats({
    required this.posts,
    required this.following,
    required this.followers,
    required this.saved,
  });

  final int posts;
  final int following;
  final int followers;
  final int saved;

  factory UserStats.fromJson(Map<String, dynamic> json) {
    return UserStats(
      posts: json['posts'] as int? ?? 0,
      following: json['following'] as int? ?? 0,
      followers: json['followers'] as int? ?? 0,
      saved: json['saved'] as int? ?? 0,
    );
  }

  factory UserStats.empty() =>
      UserStats(posts: 0, following: 0, followers: 0, saved: 0);
}
