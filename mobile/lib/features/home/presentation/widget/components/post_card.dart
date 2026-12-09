import 'package:lottie/lottie.dart';
import 'package:elearning_social_mobile/features/home/data/services/post_service.dart';
import 'package:flutter/material.dart';
import '../../../../../core/constants/api_constants.dart';
import 'package:elearning_social_mobile/core/utils/reaction_picker_controller.dart';
import 'package:elearning_social_mobile/features/home/presentation/widget/components/comment_sheet.dart';
import 'package:elearning_social_mobile/features/home/presentation/screen/photo_view_screen.dart';
import 'package:elearning_social_mobile/features/home/presentation/widget/components/share_sheet.dart';
import 'package:elearning_social_mobile/features/home/data/models/post_model.dart';
import 'package:elearning_social_mobile/core/utils/image_url.dart';
import 'package:elearning_social_mobile/features/auth/data/services/profile_service.dart';
import 'package:video_player/video_player.dart';

class PostCard extends StatefulWidget {
  const PostCard({
    super.key,
    required this.postId,   
    required this.userId,
    required this.userName,
    required this.timeAgo,
    required this.content,
    this.avatarPath,
    this.imageUrls = const [],
    this.videoUrl,  
    this.likeCount = 0,
    this.commentCount = 0,
    this.viewCount = 0,
    this.shareCount = 0,
    this.sharedPost,
    this.onTapProfile,
    this.myReaction,
    this.isFollowing = false,
    this.onToggleFollow,
    this.isOwnPost = false,
  });

  final int postId;  
  final int userId;             
  final String userName;
  final String timeAgo;
  final String content;
  final String? avatarPath;
  final List<String> imageUrls;
  final String? videoUrl;             
  final int likeCount;
  final int commentCount;
  final int viewCount;
  final int shareCount;
  final PostFeedItem? sharedPost;
  final VoidCallback? onTapProfile;
  final String? myReaction;
  final bool isFollowing;
  final ValueChanged<bool>? onToggleFollow;
  final bool isOwnPost;

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  static const Color _primaryColor = Color.fromARGB(255, 4, 130, 213);

  final PostService _postService = PostService();
  final GlobalKey _likeButtonKey = GlobalKey();

  late String? _myReaction = widget.myReaction;
  late int _likeCount = widget.likeCount;
  late int _commentCount = widget.commentCount;
  late int _shareCount = widget.shareCount;

  final ProfileService _profileService = ProfileService();
  late bool _isFollowing = widget.isFollowing;
  bool _isFollowLoading = false;  
  bool _isSaved = false;

  VideoPlayerController? _videoController;
  bool _isVideoInitialized = false;
  bool _isVideoPlaying = false;

   @override
  void initState() {
    super.initState();
    _initVideoIfNeeded();         
  }

  void _initVideoIfNeeded() {
    if (widget.videoUrl == null || widget.videoUrl!.isEmpty) return;

    final url = widget.videoUrl!.startsWith('http')
        ? widget.videoUrl!
        : '${ApiConstants.baseUrl}${widget.videoUrl}';

    _videoController = VideoPlayerController.networkUrl(Uri.parse(url))
      ..initialize().then((_) {
        if (mounted) {
          setState(() => _isVideoInitialized = true);
        }
      });
  }

  static const Map<String, String> _reactionAssets = {
    'like': 'assets/animations/reactions/like.json',
    'love': 'assets/animations/reactions/love.json',
    'haha': 'assets/animations/reactions/haha.json',
    'wow': 'assets/animations/reactions/wow.json',
    'sad': 'assets/animations/reactions/sad.json',
    'angry': 'assets/animations/reactions/angry.json',
  };

  @override
  void dispose() {
    ReactionPickerController.dismiss();
    super.dispose();
  }

  //preview_profile
  

  Future<void> _sendReaction(String type) async {
    final wasReaction = _myReaction;
    setState(() {
      if (wasReaction == type) {
        _myReaction = null;
        _likeCount = (_likeCount - 1).clamp(0, 999999);
      } else {
        if (wasReaction == null) _likeCount += 1;
        _myReaction = type;
      }
    });
      ReactionPickerController.dismiss();

    try {
      if (_myReaction == null) {
        await _postService.unreact(widget.postId);
      } else {
        await _postService.react(widget.postId, _myReaction!);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _myReaction = wasReaction;
          _likeCount = widget.likeCount;
        });
      }
    }
  }

  void _onLikeTap() {
    if (_myReaction != null) {
      _sendReaction(_myReaction!);
    } else {
      _sendReaction('like');
    }
  }

  void _toggleSave() {
    setState(() => _isSaved = !_isSaved);
  }

  //function follow
  Future<void> _toggleFollow() async {
    if (_isFollowLoading) return;
    setState(() => _isFollowLoading = true);

    final wasFollowing = _isFollowing;
    setState(() => _isFollowing = !_isFollowing);

    try {
      if (_isFollowing) {
        await _profileService.followUser(widget.userId);
      } else {
        await _profileService.unfollowUser(widget.userId);
      }
    } catch (e) {
      if (mounted) setState(() => _isFollowing = wasFollowing);
    } finally {
      if (mounted) setState(() => _isFollowLoading = false);
    }
  }

  //preview_photo
  bool _hasCountedView = false;

  void _openPhotoViewer(int index) {
    if (!_hasCountedView) {
      _hasCountedView = true;
      _postService.incrementView(widget.postId);
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PhotoViewScreen(
          imageUrls: widget.imageUrls,
          initialIndex: index,
        ),
      ),
    );
  }

  void _showPicker() {
      ReactionPickerController.dismiss();

    final renderBox = _likeButtonKey.currentContext!.findRenderObject() as RenderBox;
    final buttonPosition = renderBox.localToGlobal(Offset.zero);
    final buttonSize = renderBox.size;
    final screenWidth = MediaQuery.of(context).size.width;
    final topSafeArea = MediaQuery.of(context).padding.top + kToolbarHeight;

    const pickerWidth = 6 * (36.0 + 4) + 16;
    const pickerHeight = 60.0;
    const margin = 8.0;

    // Center picker Like  horizontal
    double left = buttonPosition.dx + (buttonSize.width / 2) - (pickerWidth / 2);
    if (left < margin) left = margin;
    if (left + pickerWidth > screenWidth - margin) {
      left = screenWidth - pickerWidth - margin;
    }

    // ដាក់ picker នៅខាងលើប៊ូតុង តែមិនឱ្យលើសពី AppBar/status bar
    double top = buttonPosition.dy - pickerHeight;
    if (top < topSafeArea) {
      top = topSafeArea;
    }

     final entry = OverlayEntry(
      builder: (context) => Stack(
        children: [
          // Barrier ថ្លា ចុចនៅខាងក្រៅ picker ដើម្បីបិទ
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: ReactionPickerController.dismiss,
            ),
          ),
          Positioned(
            left: left,
            top: top,
            width: pickerWidth,
            child: Material(
              color: Colors.transparent,
              child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 12, offset: const Offset(0, 4)),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: _reactionAssets.entries.map((entry) {
                return GestureDetector(
                  onTap: () => _sendReaction(entry.key),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: SizedBox(
                      width: 30,
                      height: 30,
                      child: Lottie.asset(entry.value, repeat: true),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
         ),
        ),
        ],
    
      ),
    );
     
     ReactionPickerController.show(context, entry);
  }

 

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 10),
          if (widget.content.isNotEmpty)
            Text(
              widget.content,
              style: const TextStyle(fontSize: 14, color: Colors.black87),
            ),
           if (widget.videoUrl != null && widget.videoUrl!.isNotEmpty) ...[  
            const SizedBox(height: 10),                                     
            _buildVideoPlayer(),                                            
          ],       

          if (widget.imageUrls.isNotEmpty) ...[
            const SizedBox(height: 10),
            _buildImageGrid(),
          ],
          if (widget.sharedPost != null) ...[
            const SizedBox(height: 10),
            _buildSharedPostPreview(widget.sharedPost!),
          ],
          const SizedBox(height: 10),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),
          const SizedBox(height: 6),
          _buildActionsRow(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        GestureDetector(
          onTap: widget.onTapProfile,
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: const Color(0xFFEAF3FB),
                backgroundImage: (widget.avatarPath != null && widget.avatarPath!.isNotEmpty)
                    ? (widget.avatarPath!.startsWith('http')
                        ? NetworkImage(widget.avatarPath!) as ImageProvider
                        : AssetImage(widget.avatarPath!) as ImageProvider)
                    : null,
                child: (widget.avatarPath == null || widget.avatarPath!.isEmpty)
                    ? const Icon(Icons.person, color: _primaryColor)
                    : null,
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.userName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: Colors.black87,
                    ),
                  ),
                  Text(
                    widget.timeAgo,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ],
          ),
        ),
        const Spacer(),
        if (!widget.isOwnPost) _buildFollowButton(),
      ],
    );
  }

  Widget _buildFollowButton() {
    return GestureDetector(
      onTap: _toggleFollow,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: _isFollowing ? Colors.grey.shade100 : _primaryColor,
          borderRadius: BorderRadius.circular(20),
          border: _isFollowing ? Border.all(color: Colors.grey.shade300) : null,
        ),
        child: Text(
          _isFollowing ? 'Following' : 'Follow',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: _isFollowing ? Colors.black87 : Colors.white,
          ),
        ),
      ),
    );
  }

  //share post
    Widget _buildSharedPostPreview(PostFeedItem original) {
    final avatarUrl = resolveImageUrl(original.avatarUrl);

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: const Color(0xFFEAF3FB),
                backgroundImage: (avatarUrl != null && avatarUrl.isNotEmpty)
                    ? NetworkImage(avatarUrl)
                    : null,
                child: (avatarUrl == null || avatarUrl.isEmpty)
                    ? const Icon(Icons.person, size: 16, color: _primaryColor)
                    : null,
              ),
              const SizedBox(width: 8),
              Text(
                original.displayName,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              ),
            ],
          ),
          if (original.content != null && original.content!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              original.content!,
              style: const TextStyle(fontSize: 13, color: Colors.black87),
            ),
          ],
          if (original.images.isNotEmpty) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: AspectRatio(
                aspectRatio: 16 / 10,
                child: _imageBox(original.images.first),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // Handles 1, 2, 3, or 4 image layouts.
  Widget _buildImageGrid() {
    final urls = widget.imageUrls;
    final count = urls.length;

     if (count == 1) {
      return GestureDetector(
        onTap: () => _openPhotoViewer(0),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: AspectRatio(aspectRatio: 16 / 10, child: _imageBox(urls[0])),
        ),
      );
    }

    if (count == 2) {
      return SizedBox(
        height: 130,
        child: Row(
          children: [
            Expanded(child: _roundedImage(urls[0], 0)),
            const SizedBox(width: 6),
            Expanded(child: _roundedImage(urls[1], 1)),
          ],
        ),
      );
    }

    // 3 images: 2x2 grid layout, bottom-right cell left empty.
    if (count == 3) {
      return SizedBox(
        height: 220,
        child: Column(
          children: [
            Expanded(
              child: Row(
                children: [
                 Expanded(child: _roundedImage(urls[0], 0)),
                  const SizedBox(width: 6),
                  Expanded(child: _roundedImage(urls[1], 1)),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: Row(
                children: [
                  Expanded(child: _roundedImage(urls[2], 2)),
                  const SizedBox(width: 6),
                  const Expanded(child: SizedBox()),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // 4+ images: 2x2 grid, column 1 = [1, 3], column 2 = [2, 4].
    return SizedBox(
      height: 270,
      width: double.infinity,
      child: Row(
        children: [
          Expanded(
            child: Column(
              children: [
                Expanded(child: _roundedImage(urls[0], 0)),
                const SizedBox(height: 6),
                Expanded(child: _roundedImage(urls[2], 2)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              children: [
                Expanded(child: _roundedImage(urls[1], 1)),
                const SizedBox(height: 8),
                Expanded(child: _roundedImage(urls[3], 3)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoPlayer() {
    if (widget.videoUrl == null || widget.videoUrl!.isEmpty) {
      return const SizedBox.shrink();
    }

    if (!_isVideoInitialized || _videoController == null) {
      return Container(
        height: 220,
        decoration: BoxDecoration(
          color: Colors.black12,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: AspectRatio(
        aspectRatio: _videoController!.value.aspectRatio,
        child: Stack(
          alignment: Alignment.center,
          children: [
            VideoPlayer(_videoController!),
            GestureDetector(
              onTap: () {
                setState(() {
                  if (_isVideoPlaying) {
                    _videoController!.pause();
                  } else {
                    _videoController!.play();
                  }
                  _isVideoPlaying = !_isVideoPlaying;
                });
              },
              child: AnimatedOpacity(
                opacity: _isVideoPlaying ? 0.0 : 1.0,
                duration: const Duration(milliseconds: 200),
                child: const Icon(
                  Icons.play_circle_fill,
                  color: Colors.white,
                  size: 64,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _roundedImage(String path, int index) {
    return GestureDetector(
      onTap: () => _openPhotoViewer(index),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: _imageBox(path),
      ),
    );
  }

  Widget _imageBox(String path) {
    if (path.startsWith('http')) {
      return Image.network(
        path,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stackTrace) => Container(
          color: const Color(0xFFEAF3FB),
          child: const Icon(
            Icons.broken_image_outlined,
            color: _primaryColor,
            size: 32,
          ),
        ),
      );
    } else if (path.startsWith('/')) {
      return Image.network(
        '${ApiConstants.baseUrl}$path',
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stackTrace) => Container(
          color: const Color(0xFFEAF3FB),
          child: const Icon(
            Icons.broken_image_outlined,
            color: _primaryColor,
            size: 32,
          ),
        ),
      );
    } else {
      return Image.asset(
        path,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stackTrace) => Container(
          color: const Color(0xFFEAF3FB),
          child: const Icon(
            Icons.image_outlined,
            color: _primaryColor,
            size: 32,
          ),
        ),
      );
    }
  }

  Widget _buildActionsRow() {
    return Row(
      children: [
        GestureDetector(
          key: _likeButtonKey,
          onTap: _onLikeTap,
          onLongPress: _showPicker,
          behavior: HitTestBehavior.opaque,
          child: Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F7FA),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_myReaction == 'like')
                  const Icon(Icons.favorite_rounded, size: 20, color: Color(0xFFEF4444))
                else if (_myReaction != null)
                  SizedBox(
                    width: 26,
                    height: 26,
                    child: Lottie.asset(_reactionAssets[_myReaction]!, repeat: false),
                  )
                else
                  Icon(Icons.favorite_border_rounded, size: 20, color: Colors.grey.shade700),
                const SizedBox(width: 4),
                Text(
                  '$_likeCount',
                  style: TextStyle(
                    fontSize: 13,
                    color: _myReaction != null ? _primaryColor : Colors.grey.shade700,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),

        _actionButton(
          icon: Icons.chat_bubble_outline_rounded,
          label: '$_commentCount ${_commentCount == 1 ? 'comment' : 'comments'}',
          color: Colors.grey.shade700,
          onTap: () {
            showCommentSheet(
              context,
              postId: widget.postId,
              onCommentAdded: () => setState(() => _commentCount++),
            );
          },
        ),
        const Spacer(),
        const SizedBox(width: 8),
        _actionButton(
          icon: _isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
          color: _isSaved ? _primaryColor : Colors.grey.shade700,
          onTap: _toggleSave,
        ),
        const SizedBox(width: 8),
        _actionButton(
          icon: Icons.ios_share_rounded,
          label: _shareCount > 0 ? '$_shareCount' : null,
          color: Colors.grey.shade700,
          onTap: () {
            showShareSheet(
              context,
              postId: widget.postId,
              userName: widget.userName,
              timeAgo: widget.timeAgo,
              content: widget.content,
              avatarPath: widget.avatarPath,
              onShared: () => setState(() => _shareCount++),
            );
          },
        ),
      ],
    );
  }

  Widget _actionButton({
    required IconData icon,
    String? label,
    required Color color,
    required VoidCallback onTap,
    double iconSize = 22,
  }) {
    final hasLabel = label != null;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 40,
        width: hasLabel ? null : 40,
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(horizontal: hasLabel ? 10 : 0),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F7FA),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: iconSize, color: color),
            if (label != null) ...[
              const SizedBox(width: 4),
              Text(label, style: TextStyle(fontSize: 13, color: color)),
            ],
          ],
        ),
      ),
    );
  }
}
