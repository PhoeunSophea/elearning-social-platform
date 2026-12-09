import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:elearning_social_mobile/core/constants/api_constants.dart';
import 'package:elearning_social_mobile/core/utils/image_url.dart';
import 'package:elearning_social_mobile/features/home/data/services/post_service.dart';

Future<void> showShareSheet(
  BuildContext context, {
  required int postId,
  required String userName,
  required String timeAgo,
  required String content,
  String? avatarPath,
  required VoidCallback onShared,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => ShareSheet(
      postId: postId,
      userName: userName,
      timeAgo: timeAgo,
      content: content,
      avatarPath: avatarPath,
      onShared: onShared,
    ),
  );
}

class ShareSheet extends StatefulWidget {
  const ShareSheet({
    super.key,
    required this.postId,
    required this.userName,
    required this.timeAgo,
    required this.content,
    this.avatarPath,
    required this.onShared,
  });

  final int postId;
  final String userName;
  final String timeAgo;
  final String content;
  final String? avatarPath;
  final VoidCallback onShared;

  @override
  State<ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends State<ShareSheet> {
  static const Color _primaryColor = Color.fromARGB(255, 4, 130, 213);
  final PostService _postService = PostService();
  final TextEditingController _noteController = TextEditingController();
  bool _isSharing = false;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _doShare() async {
    if (_isSharing) return;
    setState(() => _isSharing = true);
    try {
      await _postService.sharePost(widget.postId, content: _noteController.text.trim());

      widget.onShared();
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Shared to your timeline!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to share: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  void _copyLink() {
    Clipboard.setData(ClipboardData(text: '${ApiConstants.baseUrl}/posts/${widget.postId}'));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Link copied!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final avatarUrl = resolveImageUrl(widget.avatarPath);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const Text('Share to', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),

            // Original post preview
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF6F8FA),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: const Color(0xFFEAF3FB),
                    backgroundImage: avatarUrl != null ? NetworkImage(avatarUrl) : null,
                    child: avatarUrl == null ? const Icon(Icons.person, color: _primaryColor) : null,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.userName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        Text(widget.timeAgo, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                        const SizedBox(height: 4),
                        Text(
                          widget.content,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            const Text('Quick Share', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 12),
            SizedBox(
              height: 76,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _quickShareAvatar('Pisey'),
                  _quickShareAvatar('Dara'),
                  _quickShareAvatar('Sokna'),
                  _quickShareAvatar('Vuthy'),
                  _moreButton(),
                ],
              ),
            ),
            const SizedBox(height: 20),

            const Text('Destinations', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 12),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 4,
              mainAxisSpacing: 12,
              children: [
                _destinationIcon(Icons.send_outlined, 'Chat', Colors.blue, onTap: () {}),
                _destinationIcon(Icons.groups_outlined, 'Group', Colors.purple, onTap: () {}),
                _destinationIcon(Icons.school_outlined, 'Course', Colors.green, onTap: () {}),
                _destinationIcon(Icons.music_note_outlined, 'Music Feed', Colors.pink, onTap: () {}),
                _destinationIcon(Icons.auto_awesome_outlined, 'My Story', Colors.orange, onTap: () {}),
                _destinationIcon(Icons.link, 'Copy Link', Colors.blueGrey, onTap: _copyLink),
                _destinationIcon(Icons.bookmark_border, 'Save', Colors.teal, onTap: () {}),
                _destinationIcon(Icons.qr_code, 'QR Share', Colors.indigo, onTap: () {}),
              ],
            ),
            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: const Color(0xFFF6F8FA),
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextField(
                controller: _noteController,
                maxLength: 120,
                maxLines: 3,
                minLines: 1,
                decoration: const InputDecoration(
                  hintText: 'Add a note (optional)...',
                  border: InputBorder.none,
                  counterText: '',
                ),
              ),
            ),
            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSharing ? null : _doShare,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                ),
                child: _isSharing
                    ? const SizedBox(
                        width: 20, height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('Share Now', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _quickShareAvatar(String name) {
    return Padding(
      padding: const EdgeInsets.only(right: 14),
      child: Column(
        children: [
          CircleAvatar(radius: 26, backgroundColor: Colors.grey.shade200, child: const Icon(Icons.person, color: Colors.grey)),
          const SizedBox(height: 4),
          Text(name, style: const TextStyle(fontSize: 11)),
        ],
      ),
    );
  }

  Widget _moreButton() {
    return Column(
      children: [
        CircleAvatar(radius: 26, backgroundColor: Colors.grey.shade100, child: const Icon(Icons.more_horiz, color: Colors.grey)),
        const SizedBox(height: 4),
        const Text('More', style: TextStyle(fontSize: 11)),
      ],
    );
  }

  Widget _destinationIcon(IconData icon, String label, Color color, {required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(fontSize: 11), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}