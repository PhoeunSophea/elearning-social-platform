import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:elearning_social_mobile/features/auth/presentation/providers/profile_provider.dart';
import '../../../../home/presentation/screen/createpost_screen.dart';
import 'package:elearning_social_mobile/core/utils/image_url.dart';

class CreatePostCard extends StatelessWidget {
  const CreatePostCard({super.key, this.onPostCreated});

  final VoidCallback? onPostCreated;

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileProvider>(
      builder: (context, profileProvider, _) {
        final user = profileProvider.currentUser;
        final resolvedAvatar = resolveImageUrl(user?.avatarUrl);

        return Container(
          margin: const EdgeInsets.only(left: 10, right: 10, top: 2, bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: const Color(0xFFF0F0F0),
                backgroundImage: resolvedAvatar != null ? NetworkImage(resolvedAvatar) : null,
                child: resolvedAvatar == null
                    ? const Icon(Icons.person, color: Colors.grey, size: 24)
                    : null,
              ),
              const SizedBox(width: 12),

              Expanded(
                child: InkWell(
                  onTap: () async {
                    final result = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute(builder: (context) => const CreatePostScreen()),
                    );
                    if (result == true) {
                      onPostCreated?.call();
                    }
                  },
                  borderRadius: BorderRadius.circular(24),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 44,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF6F8FA),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: const IgnorePointer(
                            child: TextField(
                              decoration: InputDecoration(
                                hintText: "What's on your mind?",
                                hintStyle: TextStyle(color: Color(0xFF8A9AA5), fontSize: 14),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Row(
                        children: [
                          _buildIcon(Icons.image_outlined, Colors.green),
                          _buildIcon(Icons.videocam_outlined, Colors.purple),
                          _buildIcon(Icons.emoji_emotions_outlined, Colors.orange),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildIcon(IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: Icon(icon, color: color, size: 24),
    );
  }
}