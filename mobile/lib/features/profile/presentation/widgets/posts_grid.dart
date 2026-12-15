import 'package:elearning_social_mobile/core/utils/image_url.dart';
import 'package:elearning_social_mobile/features/home/data/models/post_model.dart';
import 'package:flutter/material.dart';

class PostsGrid extends StatefulWidget {
  const PostsGrid({
    super.key,
    required this.posts,
    this.isLoading = false,
    this.error,
    this.onRetry,
  });

  final List<PostFeedItem> posts;
  final bool isLoading;
  final String? error;
  final VoidCallback? onRetry;

  @override
  State<PostsGrid> createState() => _PostsGridState();
}

class _PostsGridState extends State<PostsGrid>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final photoPosts = widget.posts
        .where((post) => post.images.isNotEmpty)
        .toList();
    final videoPosts = widget.posts
        .where((post) => (post.videoUrl ?? '').isNotEmpty)
        .toList();

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFF0F2F5)),
      ),
      child: Column(
        children: [
          TabBar(
            controller: _tabController,
            labelColor: const Color(0xFF168BE1),
            unselectedLabelColor: const Color(0xFF8B929B),
            indicatorColor: const Color(0xFF168BE1),
            indicatorSize: TabBarIndicatorSize.label,
            tabs: const [
              Tab(icon: Icon(Icons.grid_view_rounded), text: 'Posts'),
              Tab(icon: Icon(Icons.photo_library_outlined), text: 'Photos'),
              Tab(icon: Icon(Icons.play_circle_outline), text: 'Videos'),
            ],
          ),
          SizedBox(
            height: 390,
            child: widget.isLoading && widget.posts.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : widget.error != null && widget.posts.isEmpty
                ? _loadError()
                : TabBarView(
                    controller: _tabController,
                    children: [
                      _postGrid(widget.posts),
                      _postGrid(photoPosts),
                      _postGrid(videoPosts),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _loadError() => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off_outlined, color: Colors.grey, size: 32),
          const SizedBox(height: 8),
          Text(
            widget.error!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.black54),
          ),
          TextButton(onPressed: widget.onRetry, child: const Text('Try again')),
        ],
      ),
    ),
  );

  Widget _postGrid(List<PostFeedItem> posts) {
    if (posts.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.photo_library_outlined,
              color: Color(0xFFBBC2CA),
              size: 38,
            ),
            SizedBox(height: 8),
            Text(
              'Nothing here yet',
              style: TextStyle(color: Color(0xFF818A95)),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(4),
      itemCount: posts.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 4,
        mainAxisSpacing: 4,
      ),
      itemBuilder: (context, index) => _postTile(posts[index]),
    );
  }

  Widget _postTile(PostFeedItem post) {
    final imageUrl = post.images.isNotEmpty
        ? resolveImageUrl(post.images.first)
        : null;
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (imageUrl != null)
            Image.network(
              imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _tileFallback(post),
            )
          else
            _tileFallback(post),
          if ((post.videoUrl ?? '').isNotEmpty)
            const Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: EdgeInsets.all(7),
                child: Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 22,
                  shadows: [Shadow(color: Colors.black54, blurRadius: 6)],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _tileFallback(PostFeedItem post) => Container(
    color: const Color(0xFFF1F4F7),
    padding: const EdgeInsets.all(8),
    alignment: Alignment.center,
    child: Text(
      (post.content ?? '').trim().isEmpty ? 'Post' : post.content!.trim(),
      maxLines: 5,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 11, color: Color(0xFF4E5965)),
    ),
  );
}
