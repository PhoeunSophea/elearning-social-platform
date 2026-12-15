import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:elearning_social_mobile/features/auth/presentation/providers/profile_provider.dart';
import 'package:elearning_social_mobile/core/utils/image_url.dart';
import 'package:elearning_social_mobile/features/home/data/models/story_model.dart';
import 'package:elearning_social_mobile/features/home/data/services/story_service.dart';
import 'package:elearning_social_mobile/features/home/presentation/screen/story_viewer_screen.dart';
import 'package:elearning_social_mobile/features/home/presentation/screen/story_camera_screen.dart';

class StoryList extends StatefulWidget {
  const StoryList({super.key});

  @override
  State<StoryList> createState() => _StoryListState();
}

class _StoryListState extends State<StoryList> {
  final StoryService _storyService = StoryService();

  List<StoryGroup> _groups = [];
  bool _isLoading = true;
  final bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _loadStories();
  }

  Future<void> _loadStories() async {
    try {
      final groups = await _storyService.getStories();
      if (mounted) {
        setState(() {
          _groups = groups;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _createStory() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const StoryCameraScreen()),
    );
    await _loadStories();
  }

  Future<void> _openViewer(int groupIndex, int? currentUserId) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StoryViewerScreen(
          groups: _groups,
          initialGroupIndex: groupIndex,
          currentUserId: currentUserId,
        ),
      ),
    );
    await _loadStories();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = context.watch<ProfileProvider>().currentUser;

    if (_isLoading) {
      return const SizedBox(
        height: 130,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    // ដកអ្នកកំពុងចូល ចេញពី list ទូទៅ ព្រោះនឹងបង្ហាញដាច់ដោយឡែកជា "Your Story" ជានិច្ច
    final myGroupIndex = _groups.indexWhere((g) => g.userId == currentUser?.id);
    final hasMyStory = myGroupIndex != -1;
    final otherGroups = List<StoryGroup>.from(_groups)
      ..removeWhere((g) => g.userId == currentUser?.id);

    return Container(
      height: 130,
      padding: const EdgeInsets.symmetric(vertical: 12),
      color: Colors.white,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(left: 2, right: 16),
        children: [
          // Your Story — ចុចលើរូប = មើល (បើមាន story), ចុចលើ + = បង្កើត
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Column(
              children: [
                GestureDetector(
                  onTap: hasMyStory
                      ? () => _openViewer(myGroupIndex, currentUser?.id)
                      : _createStory,
                  child: Stack(
                    children: [
                      Container(
                        width: 68,
                        height: 70,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: hasMyStory
                                ? const Color.fromARGB(255, 4, 130, 213)
                                : Colors.grey[200]!,
                            width: hasMyStory ? 2.5 : 1,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(2.0),
                          child: CircleAvatar(
                            backgroundColor: Colors.grey[300],
                            backgroundImage:
                                resolveImageUrl(currentUser?.avatarUrl) != null
                                ? NetworkImage(
                                    resolveImageUrl(currentUser!.avatarUrl)!,
                                  )
                                : null,
                            child:
                                resolveImageUrl(currentUser?.avatarUrl) == null
                                ? const Icon(
                                    Icons.person,
                                    color: Colors.white,
                                    size: 32,
                                  )
                                : null,
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: _createStory,
                          child: Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              color: const Color.fromARGB(255, 4, 130, 213),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: _isUploading
                                ? const Padding(
                                    padding: EdgeInsets.all(4),
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(
                                    Icons.add,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Your Story',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          // Story របស់អ្នកដទៃ
          ...otherGroups.asMap().entries.map((entry) {
            final group = entry.value;
            final realIndex = _groups.indexOf(group);
            final avatarUrl = resolveImageUrl(group.avatarUrl);

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: GestureDetector(
                onTap: () => _openViewer(realIndex, currentUser?.id),
                child: Column(
                  children: [
                    Container(
                      width: 68,
                      height: 70,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color.fromARGB(255, 4, 130, 213),
                          width: 2.5,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(3.0),
                        child: CircleAvatar(
                          backgroundColor: Colors.grey[200],
                          backgroundImage: avatarUrl != null
                              ? NetworkImage(avatarUrl)
                              : null,
                          child: avatarUrl == null
                              ? const Icon(Icons.person, color: Colors.grey)
                              : null,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      group.displayName,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.black87,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
