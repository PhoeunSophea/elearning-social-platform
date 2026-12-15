import 'package:flutter/material.dart';
import 'package:elearning_social_mobile/core/utils/image_url.dart';
import 'package:elearning_social_mobile/features/home/data/models/story_model.dart';
import 'package:elearning_social_mobile/features/home/data/services/story_service.dart';

class StoryViewerScreen extends StatefulWidget {
  const StoryViewerScreen({
    super.key,
    required this.groups,
    required this.initialGroupIndex,
    required this.currentUserId,
  });

  final List<StoryGroup> groups;
  final int initialGroupIndex;
  final int? currentUserId;

  @override
  State<StoryViewerScreen> createState() => _StoryViewerScreenState();
}

class _StoryViewerScreenState extends State<StoryViewerScreen>
    with SingleTickerProviderStateMixin {
  static const _storyDuration = Duration(seconds: 5);

  late int _groupIndex = widget.initialGroupIndex;
  int _storyIndex = 0;
  late AnimationController _controller;
  late PageController _pageController;
  bool _isPaused = false;
  final StoryService _storyService = StoryService();
  final Map<int, bool> _liked = {};
  final Map<int, bool> _saved = {};
  final Map<int, int> _likeCounts = {};
  final Set<int> _pendingReactions = {};
  final Map<int, int> _imageRetry = {};

  StoryGroup get _group => widget.groups[_groupIndex];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _groupIndex);
    _controller = AnimationController(vsync: this, duration: _storyDuration)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) _nextStory();
      });
    _startStory();
  }

  void _startStory() {
    setState(() => _isPaused = false);
    _controller
      ..reset()
      ..forward();
  }

  void _togglePause() {
    setState(() {
      _isPaused = !_isPaused;
      if (_isPaused) {
        _controller.stop();
      } else {
        _controller.forward();
      }
    });
  }

  void _nextStory() {
    final stories = _group.stories;
    if (_storyIndex < stories.length - 1) {
      setState(() => _storyIndex++);
      _startStory();
    } else {
      _nextGroup();
    }
  }

  void _prevStory() {
    if (_storyIndex > 0) {
      setState(() => _storyIndex--);
      _startStory();
    } else {
      _prevGroup();
    }
  }

  void _nextGroup() {
    if (_groupIndex < widget.groups.length - 1) {
      setState(() {
        _groupIndex++;
        _storyIndex = 0;
      });
      _pageController.animateToPage(
        _groupIndex,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
      _startStory();
    } else {
      Navigator.pop(context);
    }
  }

  void _prevGroup() {
    if (_groupIndex > 0) {
      setState(() {
        _groupIndex--;
        _storyIndex = 0;
      });
      _pageController.animateToPage(
        _groupIndex,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
      _startStory();
    } else {
      Navigator.pop(context);
    }
  }

  Future<void> _showStoryMenu(StoryItem story) async {
    if (_group.userId != widget.currentUserId) return;
    final shouldDelete = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: const Color(0xFF202020),
      builder: (context) => SafeArea(
        child: ListTile(
          leading: const Icon(Icons.delete_outline, color: Colors.redAccent),
          title: const Text(
            'Delete story',
            style: TextStyle(color: Colors.white),
          ),
          onTap: () => Navigator.pop(context, true),
        ),
      ),
    );
    if (shouldDelete != true || !mounted) return;
    try {
      await _storyService.deleteStory(story.id);
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not delete this story. Please try again.'),
        ),
      );
    }
  }

  Future<void> _toggleReaction(StoryItem story, String type) async {
    if (_pendingReactions.contains(story.id)) return;
    setState(() => _pendingReactions.add(story.id));
    try {
      final active = await _storyService.toggleReaction(story.id, type);
      if (!mounted) return;
      setState(() {
        if (type == 'like') {
          final wasLiked = _liked[story.id] ?? story.liked;
          _liked[story.id] = active;
          _likeCounts[story.id] =
              (_likeCounts[story.id] ?? story.likeCount) +
              (active && !wasLiked
                  ? 1
                  : !active && wasLiked
                  ? -1
                  : 0);
        } else {
          _saved[story.id] = active;
        }
      });
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not update this story. Try again.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _pendingReactions.remove(story.id));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.groups.isEmpty ||
        widget.groups.every((group) => group.stories.isEmpty)) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Text(
            'No stories to show',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onLongPress: () => setState(() {
          _isPaused = true;
          _controller.stop();
        }),
        onLongPressUp: () => setState(() {
          _isPaused = false;
          _controller.forward();
        }),
        onVerticalDragEnd: (details) {
          if ((details.primaryVelocity ?? 0) > 200) Navigator.pop(context);
        },
        child: PageView.builder(
          controller: _pageController,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: widget.groups.length,
          itemBuilder: (context, groupIdx) {
            final group = widget.groups[groupIdx];
            final story = groupIdx == _groupIndex
                ? group.stories[_storyIndex]
                : group.stories.first;

            return Stack(
              fit: StackFit.expand,
              children: [
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  width: MediaQuery.of(context).size.width / 3,
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTap: _prevStory,
                  ),
                ),

                // តំបន់ tap បន្ទាប់ — កណ្តាល (ទុក right-side action bar ទុកសម្រាប់ action icons)
                Positioned(
                  left: MediaQuery.of(context).size.width / 3,
                  right: 72, // reserve 72px for side action bar
                  top: 0,
                  bottom: 0,
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTap: _nextStory,
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: Container(
                      color: const Color(0xFF090A0D),
                      alignment: Alignment.center,
                      child: Image.network(
                        resolveImageUrl(story.imageUrl) ?? story.imageUrl,
                        key: ValueKey(
                          '${story.id}-${_imageRetry[story.id] ?? 0}',
                        ),
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.high,
                        loadingBuilder: (context, child, progress) {
                          if (progress == null) return child;
                          final expected = progress.expectedTotalBytes;
                          final value = expected == null
                              ? null
                              : progress.cumulativeBytesLoaded / expected;
                          return Center(
                            child: SizedBox(
                              width: 42,
                              height: 42,
                              child: CircularProgressIndicator(
                                value: value,
                                strokeWidth: 2.5,
                                color: Colors.white70,
                              ),
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) {
                          final imageUrl =
                              resolveImageUrl(story.imageUrl) ?? story.imageUrl;
                          debugPrint(
                            'Story image failed to load ($imageUrl): $error',
                          );
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(32),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.broken_image_outlined,
                                    color: Colors.white54,
                                    size: 42,
                                  ),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'This story image could not load.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: Colors.white70),
                                  ),
                                  const SizedBox(height: 14),
                                  OutlinedButton.icon(
                                    onPressed: () => setState(() {
                                      _imageRetry[story.id] =
                                          (_imageRetry[story.id] ?? 0) + 1;
                                    }),
                                    icon: const Icon(Icons.refresh, size: 18),
                                    label: const Text('Try again'),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 50,
                  left: 12,
                  right: 12,
                  child: Column(
                    children: [
                      Row(
                        children: List.generate(group.stories.length, (i) {
                          return Expanded(
                            child: Container(
                              height: 3,
                              margin: const EdgeInsets.symmetric(horizontal: 2),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.4),
                                borderRadius: BorderRadius.circular(2),
                              ),
                              child: groupIdx == _groupIndex
                                  ? AnimatedBuilder(
                                      animation: _controller,
                                      builder: (context, _) =>
                                          FractionallySizedBox(
                                            alignment: Alignment.centerLeft,
                                            widthFactor: i < _storyIndex
                                                ? 1
                                                : i == _storyIndex
                                                ? _controller.value
                                                : 0,
                                            child: Container(
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                borderRadius:
                                                    BorderRadius.circular(2),
                                              ),
                                            ),
                                          ),
                                    )
                                  : Container(
                                      decoration: BoxDecoration(
                                        color: i < 1
                                            ? Colors.white
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    ),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: Colors.grey.shade700,
                            backgroundImage:
                                resolveImageUrl(group.avatarUrl) != null
                                ? NetworkImage(
                                    resolveImageUrl(group.avatarUrl)!,
                                  )
                                : null,
                            child: resolveImageUrl(group.avatarUrl) == null
                                ? const Icon(
                                    Icons.person,
                                    color: Colors.white,
                                    size: 18,
                                  )
                                : null,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            group.displayName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white10,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.white24),
                            ),
                            child: Text(
                              _ageLabel(story.createdAt),
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const Spacer(),
                          GestureDetector(
                            onTap: _togglePause,
                            child: Icon(
                              _isPaused ? Icons.play_arrow : Icons.pause,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (_group.userId == widget.currentUserId)
                            GestureDetector(
                              onTap: () => _showStoryMenu(story),
                              child: const Icon(
                                Icons.more_vert,
                                color: Colors.white,
                              ),
                            ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.white10,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // — Heart, Comment, Send, More
                Positioned(
                  right: 12,
                  top: MediaQuery.of(context).size.height / 2 - 120,
                  child: Column(
                    children: [
                      // top reaction emojis
                      _reactionButton(story, 'like'),
                      const SizedBox(height: 16),
                      _reactionButton(story, 'save'),
                      // share and more buttons removed as requested
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  String _ageLabel(DateTime createdAt) {
    final age = DateTime.now().difference(createdAt);
    if (age.isNegative || age.inMinutes < 1) return 'now';
    if (age.inHours < 1) return '${age.inMinutes}m';
    if (age.inHours < 24) return '${age.inHours}h';
    return '${age.inDays}d';
  }

  Widget _reactionButton(StoryItem story, String type) {
    final liked = _liked[story.id] ?? story.liked;
    final saved = _saved[story.id] ?? story.saved;
    final selected = type == 'like' ? liked : saved;
    final count = _likeCounts[story.id] ?? story.likeCount;
    final icon = type == 'like'
        ? (selected ? Icons.favorite : Icons.favorite_border)
        : (selected ? Icons.bookmark : Icons.bookmark_border);
    return GestureDetector(
      onTap: _pendingReactions.contains(story.id)
          ? null
          : () => _toggleReaction(story, type),
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: selected ? Colors.white10 : Colors.black26,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(
              icon,
              color: selected ? Colors.pinkAccent : Colors.white,
              size: 24,
            ),
          ),
          if (type == 'like' && count > 0) ...[
            const SizedBox(height: 6),
            Text(
              '$count',
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }
}
