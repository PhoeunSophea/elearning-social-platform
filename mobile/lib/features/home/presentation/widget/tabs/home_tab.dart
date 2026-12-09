import 'package:elearning_social_mobile/core/utils/reaction_picker_controller.dart';
import 'package:elearning_social_mobile/core/utils/image_url.dart';
import 'package:provider/provider.dart';
import 'package:elearning_social_mobile/features/auth/presentation/providers/profile_provider.dart';
import 'package:flutter/material.dart';
import 'package:elearning_social_mobile/features/home/data/models/post_model.dart';
import 'package:elearning_social_mobile/features/home/data/services/post_service.dart';
import 'package:elearning_social_mobile/features/home/presentation/widget/components/course_card.dart';
import 'package:elearning_social_mobile/features/home/presentation/widget/components/createpost_card.dart';
import 'package:elearning_social_mobile/features/home/presentation/widget/components/post_card.dart';
import 'package:elearning_social_mobile/features/home/presentation/widget/components/story_list.dart';
import 'package:elearning_social_mobile/core/utils/time_ago.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key, this.scrollController, this.onLogout});

  final ScrollController? scrollController;
  final VoidCallback? onLogout;

  @override
  State<HomeTab> createState() => HomeTabState(); 
}


class HomeTabState extends State<HomeTab> {
  bool showCourseCard = true;
  
  final PostService _postService = PostService();
  
  List<PostFeedItem> _posts = [];
  bool _isLoading = true;

   @override
  void initState() {
    super.initState();
    _fetchPosts();
    widget.scrollController?.addListener(_dismissPicker);
  }

  void _dismissPicker() {
    ReactionPickerController.dismiss();
  }

  // មុខងារនេះអាចហៅបានពីខាងក្រៅដោយប្រើ GlobalKey
  Future<void> refreshPosts() async {
    await _fetchPosts();
  }

  Future<void> _fetchPosts() async {
    try {
      final posts = await _postService.getPosts();
      if (mounted) {
        setState(() {
          _posts = posts;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
      debugPrint("Error fetching posts: $e");
    }
  }
  
  @override
  void dispose() {
    widget.scrollController?.removeListener(_dismissPicker);
    super.dispose();
  }

  @override
  @override
  Widget build(BuildContext context) {
    // បន្ថែម RefreshIndicator នៅទីនេះ
    return RefreshIndicator(
      onRefresh: refreshPosts, // ហៅមុខងារ refreshPosts ដែលបងមានស្រាប់
      child: CustomScrollView(
        controller: widget.scrollController,
     
        physics: const AlwaysScrollableScrollPhysics(), 
       slivers: [
          SliverAppBar(
            backgroundColor: const Color(0xFFF8F7FC),
            surfaceTintColor: Colors.transparent,
            elevation: 0.5,
            floating: true,
            snap: true,
            titleSpacing: 12,
            title: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Image.asset(
                    'assets/images/logo.png',
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.school,
                      size: 20,
                      color: Color.fromARGB(255, 4, 130, 213),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'E-Learning',
                  style: TextStyle(
                    color: Color.fromARGB(255, 4, 130, 213),
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.search_rounded, color: Colors.black87),
                onPressed: () {},
              ),
              IconButton(
                icon: const Icon(Icons.notifications_none_rounded, color: Colors.black87),
                onPressed: () {},
              ),
              IconButton(
                icon: const Icon(Icons.logout_rounded, color: Colors.black87),
                onPressed: widget.onLogout,
              ),
              const SizedBox(width: 8),
            ],
          ),
          const SliverToBoxAdapter(child: StoryList()),
          SliverToBoxAdapter(
            child: CreatePostCard(onPostCreated: refreshPosts),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 2)),

          if (showCourseCard)
            SliverToBoxAdapter(
              child: CourseCard(
                onDelete: () {
                  setState(() {
                    showCourseCard = false;
                  });
                },
              ),
            ),

          SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              if (_isLoading && _posts.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 50),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              
              
              if (_posts.isEmpty) return const SizedBox.shrink();

              final post = _posts[index];
              final currentUser = context.watch<ProfileProvider>().currentUser;
              final isOwnPost = currentUser != null && post.userId == currentUser.id;

              return PostCard(
                key: ValueKey(post.id),
                postId: post.id,
                userId: post.userId,
                userName: isOwnPost ? currentUser.displayName : post.displayName,
                timeAgo: timeAgo(post.createdAt),
                content: post.content ?? "",
                avatarPath: resolveImageUrl(isOwnPost ? currentUser.avatarUrl : post.avatarUrl),
                imageUrls: post.images,
                videoUrl: post.videoUrl,           
                likeCount: post.reactionCount,
                myReaction: post.myReaction,
                commentCount: post.commentCount,
                viewCount: post.viewCount,
                shareCount: post.shareCount,
                sharedPost: post.sharedPost,
                isFollowing: post.isFollowing,
                onTapProfile: () {},
                isOwnPost: isOwnPost,
              );
         }, childCount: _isLoading && _posts.isEmpty ? 1 : _posts.length),
          ),
          const SliverToBoxAdapter(
            child: SizedBox(height: 100),
          ),
        ],
      ),
    );
  }
}
