import 'package:flutter/material.dart';
import 'package:elearning_social_mobile/features/home/data/models/comment_model.dart';
import 'package:elearning_social_mobile/features/home/data/services/post_service.dart';
import 'package:elearning_social_mobile/core/utils/image_url.dart';
import 'package:elearning_social_mobile/core/utils/time_ago.dart';

// Call this to open the comments bottom sheet for a given post.
Future<void> showCommentSheet(
  BuildContext context, {
  required int postId,
  required VoidCallback onCommentAdded,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => CommentSheet(postId: postId, onCommentAdded: onCommentAdded),
  );
}

class CommentSheet extends StatefulWidget {
  const CommentSheet({super.key, required this.postId, required this.onCommentAdded});

  final int postId;
  final VoidCallback onCommentAdded;

  @override
  State<CommentSheet> createState() => _CommentSheetState();
}

class _CommentSheetState extends State<CommentSheet> {
  static const Color _primaryColor = Color.fromARGB(255, 4, 130, 213);

  final PostService _postService = PostService();
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  List<Comment> _comments = [];
  bool _isLoading = true;
  bool _isSending = false;

  // ពេលចុច "Reply" លើ comment ណាមួយ, ទុក id នោះ + ឈ្មោះ
  int? _replyToId;
  String? _replyToName;

  @override
  void initState() {
    super.initState();
    _loadComments();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _loadComments() async {
    setState(() => _isLoading = true);
    try {
      final comments = await _postService.getComments(widget.postId);
      if (mounted) setState(() { _comments = comments; _isLoading = false; });
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _startReply(Comment c) {
    setState(() {
      _replyToId = c.id;
      _replyToName = c.displayName;
    });
    _focusNode.requestFocus();
  }

  void _cancelReply() {
    setState(() {
      _replyToId = null;
      _replyToName = null;
    });
  }

  Future<void> _toggleLike(Comment c) async {
  final wasLiked = c.myReaction;
  final oldCount = c.reactionCount;

  setState(() {
    _updateCommentInTree(c.id, c.copyWith(
      myReaction: !wasLiked,
      reactionCount: wasLiked ? oldCount - 1 : oldCount + 1,
    ));
  });

  try {
    if (wasLiked) {
      await _postService.unreactComment(c.id);
    } else {
      await _postService.reactComment(c.id);
    }
  } catch (e) {
    if (mounted) {
      setState(() {
        _updateCommentInTree(c.id, c.copyWith(
          myReaction: wasLiked,
          reactionCount: oldCount,
        ));
      });
    }
  }
}

void _updateCommentInTree(int commentId, Comment updated) {
  _comments = _comments.map((c) {
    if (c.id == commentId) return updated;
    if (c.replies.any((r) => r.id == commentId)) {
      final newReplies = c.replies.map((r) => r.id == commentId ? updated : r).toList();
      return Comment(
        id: c.id, postId: c.postId, userId: c.userId, userName: c.userName,
        firstName: c.firstName, lastName: c.lastName, avatarUrl: c.avatarUrl,
        parentId: c.parentId, content: c.content, createdAt: c.createdAt,
        reactionCount: c.reactionCount, myReaction: c.myReaction,
        replies: newReplies,
      );
    }
    return c;
  }).toList();
}

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _isSending) return;

    setState(() => _isSending = true);
    try {
      await _postService.createComment(widget.postId, text, parentId: _replyToId);
      _controller.clear();
      _cancelReply();
      widget.onCommentAdded();
      await _loadComments();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to post comment: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  int _totalCount(List<Comment> list) {
    var count = 0;
    for (final c in list) {
      count += 1 + c.replies.length;
    }
    return count;
  }

  @override
  Widget build(BuildContext context) {
   
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            // Drag handle
            Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 6),
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Comments', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                      Text(
                        '${_totalCount(_comments)} conversations',
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(height: 20),
            // List
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _comments.isEmpty
                      ? const Center(child: Text('No comments yet. Be the first!'))
                      : ListView.builder(
                          controller: scrollController,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _comments.length,
                          itemBuilder: (context, index) => _buildCommentTile(_comments[index]),
                        ),
            ),
            // Input bar
            // Input bar
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_replyToId != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6, left: 44),
                        child: Row(
                          children: [
                            Text('Replying to $_replyToName', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                            const Spacer(),
                            GestureDetector(
                              onTap: _cancelReply,
                              child: const Icon(Icons.close, size: 16, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    Row(
                      children: [
                        // ប៊ូតុង + ខាងក្រៅ
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: _primaryColor.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.add, color: _primaryColor, size: 20),
                        ),
                        const SizedBox(width: 10),
                        // Input pill ជាមួយ icon ខាងក្នុង
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.only(left: 16, right: 6, top: 4, bottom: 4),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(26),
                              border: Border.all(color: _primaryColor.withValues(alpha: 0.3)),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _controller,
                                    focusNode: _focusNode,
                                    minLines: 1,
                                    maxLines: 4,
                                    style: const TextStyle(fontSize: 15),
                                    decoration: const InputDecoration(
                                      hintText: 'Write a comment...',
                                      border: InputBorder.none,
                                      isDense: true,
                                      contentPadding: EdgeInsets.symmetric(vertical: 7),
                                    ),
                                    onSubmitted: (_) => _send(),
                                  ),
                                ),
                                Icon(Icons.emoji_emotions_outlined, size: 20, color: Colors.grey.shade500),
                                const SizedBox(width: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.grey.shade400),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text('GIF', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey.shade600)),
                                ),
                                const SizedBox(width: 10),
                                Icon(Icons.image_outlined, size: 20, color: Colors.grey.shade500),
                                const SizedBox(width: 4),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // ប៊ូតុង Send gradient
                        _isSending
                            ? const SizedBox(width: 40, height: 40, child: Padding(padding: EdgeInsets.all(10), child: CircularProgressIndicator(strokeWidth: 2)))
                            : GestureDetector(
                                onTap: _send,
                                child: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(
                                      colors: [Color(0xFF6D8DF7), Color(0xFF7B68EE)],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                  ),
                                  child: const Icon(Icons.send, color: Colors.white, size: 18),
                                ),
                              ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCommentTile(Comment c) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSingleComment(c, isReply: false),
          if (c.replies.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 34, top: 8),
              child: Column(
                children: c.replies.map((r) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _buildSingleComment(r, isReply: true),
                )).toList(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSingleComment(Comment c, {required bool isReply}) {
    final avatarUrl = resolveImageUrl(c.avatarUrl);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: isReply ? 15 : 18,
          backgroundColor: const Color(0xFFF0F0F0),
          backgroundImage: avatarUrl != null ? NetworkImage(avatarUrl) : null,
          child: avatarUrl == null ? Icon(Icons.person, size: isReply ? 15 : 18, color: Colors.grey) : null,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(c.displayName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(width: 6),
                  Text(timeAgo(c.createdAt), style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                ],
              ),
              const SizedBox(height: 2),
              Text(c.content, style: const TextStyle(fontSize: 14)),
             const SizedBox(height: 6),
              Row(
                children: [
                  GestureDetector(
                    onTap: () => _toggleLike(c),
                    child: Icon(
                      c.myReaction ? Icons.favorite : Icons.favorite_border,
                      size: 14,
                      color: c.myReaction ? Colors.red : Colors.grey.shade500,
                    ),
                  ),
                  if (c.reactionCount > 0) ...[
                    const SizedBox(width: 4),
                    Text('${c.reactionCount}', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                  ],
                  const SizedBox(width: 14),
                  GestureDetector(
                    onTap: () => _startReply(c),
                    child: Text('Reply', style: TextStyle(color: Colors.grey.shade600, fontSize: 12, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ],
          ),
        ),
        Column(
          children: [
            Icon(Icons.more_horiz, size: 18, color: Colors.grey.shade400),
            const SizedBox(height: 10),
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Icon(Icons.emoji_emotions_outlined, size: 15, color: Colors.grey.shade500),
            ),
          ],
        ),
      ],
    );
  }
}