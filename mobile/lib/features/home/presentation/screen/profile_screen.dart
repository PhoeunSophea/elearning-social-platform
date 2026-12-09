import 'package:flutter/material.dart';

import 'package:elearning_social_mobile/features/auth/data/models/user.dart';
import 'package:elearning_social_mobile/features/auth/data/services/profile_service.dart';
import 'package:elearning_social_mobile/features/home/data/models/post_model.dart';
import 'package:elearning_social_mobile/features/home/data/services/post_service.dart';
import 'package:elearning_social_mobile/features/profile/presentation/widgets/profile_header.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _profileService = ProfileService();
  final _postService = PostService();

  User? _user;
  UserStats _stats = UserStats.empty();
  List<PostFeedItem> _posts = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Fetch profile info, stats, and posts in parallel.
      final results = await Future.wait([
        _profileService.getMe(),
        _profileService.getMeStats(),
        _postService.getMyPosts(),
      ]);

      setState(() {
        _user = results[0] as User;
        _stats = results[1] as UserStats;
        _posts = results[2] as List<PostFeedItem>;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? _buildError()
                : RefreshIndicator(
                    onRefresh: _loadProfile,
                    child: _buildProfile(),
                  ),
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            Text(
              _error ?? 'Something went wrong',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadProfile,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfile() {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        // The existing polished header widget (cover animation, avatar, edit/share buttons).
        ProfileHeader(user: _user),

        const SizedBox(height: 8),

        // Stats row — real counts from GET /me/stats
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _statItem('Posts', _stats.posts),
                _statItem('Followers', _stats.followers),
                _statItem('Following', _stats.following),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),
        const Divider(height: 1),

        _posts.isEmpty
            ? Padding(
                padding: const EdgeInsets.all(32),
                child: Center(
                  child: Text(
                    'No posts yet',
                    style: TextStyle(color: Colors.grey.shade500),
                  ),
                ),
              )
            : _buildPostsGrid(),
      ],
    );
  }

  Widget _buildPostsGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(2),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _posts.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 2,
        mainAxisSpacing: 2,
      ),
      itemBuilder: (context, index) {
        final post = _posts[index];
        final thumbnail = post.images.isNotEmpty ? post.images.first : null;

        return GestureDetector(
          onTap: () {
            // TODO: navigate to post detail screen
          },
          child: Container(
            color: Colors.grey.shade200,
            child: thumbnail != null
                ? Image.network(
                    thumbnail,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.broken_image, color: Colors.grey),
                  )
                : post.videoUrl != null
                    ? const Icon(Icons.play_circle_outline,
                        color: Colors.grey, size: 32)
                    : Padding(
                        padding: const EdgeInsets.all(6),
                        child: Center(
                          child: Text(
                            post.content ?? '',
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 11),
                          ),
                        ),
                      ),
          ),
        );
      },
    );
  }

  Widget _statItem(String label, int value) {
    return Column(
      children: [
        Text(
          '$value',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
      ],
    );
  }
}