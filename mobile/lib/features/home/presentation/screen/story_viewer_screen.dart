import 'package:flutter/material.dart';
import 'package:elearning_social_mobile/core/utils/image_url.dart';
import 'package:elearning_social_mobile/features/home/data/models/story_model.dart';

class StoryViewerScreen extends StatefulWidget {
  const StoryViewerScreen({
    super.key,
    required this.groups,
    required this.initialGroupIndex,
  });

  final List<StoryGroup> groups;
  final int initialGroupIndex;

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
  final List<String> _sideEmojis = ['❤️', '🙌', '🔥', '👏'];
  final Map<String, int> _reactionCounts = {'❤️': 1, '🙌': 0, '🔥': 0, '👏': 0};
  final Set<String> _selectedReactions = {};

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

  @override
  void dispose() {
    _controller.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
                Image.network(
                  resolveImageUrl(story.imageUrl) ?? story.imageUrl,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                  errorBuilder: (context, error, stackTrace) =>
                      Container(color: Colors.grey.shade900),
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
                            child: const Text(
                              '1h',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: () {},
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white10,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: Colors.white24),
                              ),
                              child: Row(
                                children: const [
                                  Icon(
                                    Icons.public,
                                    size: 14,
                                    color: Colors.white70,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    'Public',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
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
                          GestureDetector(
                            onTap: () {},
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
                      for (final e in _sideEmojis) ...[
                        _reactionButton(e),
                        const SizedBox(height: 12),
                      ],
                      // share and more buttons removed as requested
                    ],
                  ),
                ),

                // ខាងក្រោម — Comment input (rounded) + send button
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 24,
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.04),
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(color: Colors.white24),
                          ),
                          child: const Text(
                            'Send message...',
                            style: TextStyle(color: Colors.white70),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: () {},
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: const BoxDecoration(
                            color: Color.fromARGB(255, 4, 130, 213),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.send,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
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

  
  Widget _reactionButton(String emoji) {
    final selected = _selectedReactions.contains(emoji);
    final count = _reactionCounts[emoji] ?? 0;
    return GestureDetector(
      onTap: () {
        setState(() {
          if (selected) {
            _selectedReactions.remove(emoji);
            _reactionCounts[emoji] = (count - 1).clamp(0, 9999);
          } else {
            _selectedReactions.add(emoji);
            _reactionCounts[emoji] = count + 1;
          }
        });
      },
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
            child: Text(emoji, style: const TextStyle(fontSize: 20)),
          ),
          if (count > 0) ...[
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
