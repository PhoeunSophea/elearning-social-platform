import 'package:flutter/material.dart';

/// Mobile version of the web "course/1/lesson" page: a video player up top,
/// and a set of tabs (Lesson, Overview, Q&A, Notes, Announcement, Reviews,
/// Learning tools) whose content swaps in below — the sidebar on web becomes
/// a horizontal scrolling tab bar here.
class LessonPlayerScreen extends StatefulWidget {
  final Map<String, dynamic> courseData;

  const LessonPlayerScreen({super.key, required this.courseData});

  @override
  State<LessonPlayerScreen> createState() => _LessonPlayerScreenState();
}

class _LessonPlayerScreenState extends State<LessonPlayerScreen> {
  static const Color _primaryColor = Color.fromARGB(255, 4, 130, 213);

  int _tabIndex = 0;
  final List<Map<String, dynamic>> _tabs = [
    {'label': 'Lesson', 'icon': Icons.menu_book_rounded},
    {'label': 'Overview', 'icon': Icons.description_outlined},
    {'label': 'Q&A', 'icon': Icons.chat_bubble_outline_rounded},
    {'label': 'Notes', 'icon': Icons.edit_note_rounded},
    {'label': 'Announcement', 'icon': Icons.campaign_outlined},
    {'label': 'Reviews', 'icon': Icons.star_border_rounded},
    {'label': 'Learning tools', 'icon': Icons.settings_outlined},
  ];

  bool _isPlaying = false;
  int _contentSubTabIndex = 0;

  // Mock section/lesson list — mirrors the web page's grouped sections.
  final List<Map<String, dynamic>> _sections = [
    {
      'title': 'Introduction to the field',
      'meta': '12/12 · 12h 30m',
      'expanded': false,
      'lessons': <Map<String, String>>[],
    },
    {
      'title': 'Core tools and setup',
      'meta': '12/12 · 12h 30m',
      'expanded': true,
      'lessons': [
        {'no': '2.1', 'title': 'Installing your tools', 'duration': '09:20'},
        {
          'no': '2.2',
          'title': 'Setting up your workspace',
          'duration': '11:10',
        },
        {
          'no': '2.3',
          'title': 'Understanding the interface',
          'duration': '13:45',
        },
        {'no': '2.4', 'title': 'Working with layers', 'duration': '10:30'},
        {'no': '2.5', 'title': 'Components & variants', 'duration': '14:20'},
        {'no': '2.6', 'title': 'Auto layout basics', 'duration': '12:00'},
      ],
    },
    {
      'title': 'Building your first project',
      'meta': '10/10 · 12h 30m',
      'expanded': false,
      'lessons': <Map<String, String>>[],
    },
    {
      'title': 'Advanced techniques',
      'meta': '8/13 · 12h 30m',
      'expanded': false,
      'lessons': <Map<String, String>>[],
    },
  ];

  @override
  Widget build(BuildContext context) {
    final course = widget.courseData;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTopBar(course),
            _buildVideoPlayer(course),
            _buildTabBar(),
            const Divider(height: 1),
            Expanded(child: _buildTabContent(course)),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(Map<String, dynamic> course) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 8, 16, 8),
      child: Row(
        children: [
          IconButton(
            padding: const EdgeInsets.only(left: 4, right: 4),
            constraints: const BoxConstraints(),
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
            onPressed: () => Navigator.pop(context),
          ),
          Expanded(
            child: Text(
              course['title'] ?? 'Lesson',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  // Video player (mock — shows the course art with a play/pause toggle and a
  // static progress bar since there's no real video source yet).
  Widget _buildVideoPlayer(Map<String, dynamic> course) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (course['image'] != null)
                Image.asset(
                  course['image'],
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => _videoFallback(course),
                )
              else
                _videoFallback(course),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.black.withValues(alpha: 0.15),
                        Colors.black.withValues(alpha: 0.45),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ),
              Center(
                child: GestureDetector(
                  onTap: () => setState(() => _isPlaying = !_isPlaying),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.9),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      color: _primaryColor,
                      size: 30,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 12,
                right: 12,
                bottom: 8,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: 0.18,
                        minHeight: 4,
                        backgroundColor: Colors.white.withValues(alpha: 0.3),
                        valueColor: const AlwaysStoppedAnimation(Colors.white),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => setState(() => _isPlaying = !_isPlaying),
                          child: Icon(
                            _isPlaying
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Icon(
                          Icons.volume_up_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          '00:12:50 / 1:12:00',
                          style: TextStyle(color: Colors.white, fontSize: 11),
                        ),
                        const Spacer(),
                        const Icon(
                          Icons.crop_free_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                        const SizedBox(width: 12),
                        const Icon(
                          Icons.settings_outlined,
                          color: Colors.white,
                          size: 16,
                        ),
                        const SizedBox(width: 12),
                        const Icon(
                          Icons.fullscreen_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _videoFallback(Map<String, dynamic> course) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: course['gradient'] ?? [_primaryColor, _primaryColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
    );
  }

  // Horizontal scrollable tabs replacing the web sidebar.
  Widget _buildTabBar() {
    return SizedBox(
      height: 46,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        itemCount: _tabs.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final isActive = _tabIndex == i;
          return GestureDetector(
            onTap: () => setState(() => _tabIndex = i),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: isActive
                    ? _primaryColor.withValues(alpha: 0.1)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isActive ? _primaryColor : Colors.grey.shade300,
                ),
              ),
              alignment: Alignment.center,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _tabs[i]['icon'],
                    size: 15,
                    color: isActive ? _primaryColor : Colors.grey.shade600,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _tabs[i]['label'],
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                      color: isActive ? _primaryColor : Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTabContent(Map<String, dynamic> course) {
    switch (_tabIndex) {
      case 0:
        return _buildLessonTab();
      case 1:
        return _buildOverviewTab(course);
      case 2:
        return _buildQnaTab();
      case 3:
        return _buildNotesTab();
      case 4:
        return _buildAnnouncementTab();
      case 5:
        return _buildReviewsTab();
      case 6:
        return _buildLearningToolsTab(course);
      default:
        return _buildComingSoonTab(_tabs[_tabIndex]['label']);
    }
  }

  // ---- Lesson tab ----
  Widget _buildLessonTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      children: [
        _buildContentSubTabs(),
        const SizedBox(height: 14),
        ..._sections.asMap().entries.map((entry) {
          final i = entry.key;
          final section = entry.value;
          return _buildSectionTile(i, section);
        }),
      ],
    );
  }

  Widget _buildContentSubTabs() {
    final labels = ['Content Course', 'AI Assistant'];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F5F8),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: List.generate(labels.length, (i) {
          final isActive = _contentSubTabIndex == i;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _contentSubTabIndex = i),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: isActive ? _primaryColor : Colors.transparent,
                  borderRadius: BorderRadius.circular(26),
                ),
                alignment: Alignment.center,
                child: Text(
                  labels[i],
                  style: TextStyle(
                    color: isActive ? Colors.white : Colors.grey.shade600,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildSectionTile(int index, Map<String, dynamic> section) {
    final bool expanded = section['expanded'];
    final lessons = section['lessons'] as List<Map<String, String>>;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () =>
                setState(() => _sections[index]['expanded'] = !expanded),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: _primaryColor.withValues(alpha: 0.1),
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: _primaryColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      section['title'],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  Text(
                    section['meta'],
                    style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: Colors.grey.shade500,
                  ),
                ],
              ),
            ),
          ),
          if (expanded && lessons.isNotEmpty)
            Column(
              children: lessons.map((lesson) {
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.play_circle_outline_rounded,
                        size: 18,
                        color: _primaryColor,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        lesson['no']!,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade500,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          lesson['title']!,
                          style: const TextStyle(fontSize: 12.5),
                        ),
                      ),
                      Text(
                        lesson['duration']!,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  // ---- Overview tab ----
  Widget _buildOverviewTab(Map<String, dynamic> course) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _primaryColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Row(
            children: [
              Icon(Icons.star_border_rounded, color: Colors.white, size: 18),
              SizedBox(width: 8),
              Text(
                'Reference course',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _overviewStat('${course['rating'] ?? 4.8}', 'Rating'),
            const SizedBox(width: 8),
            _overviewStat('${course['students'] ?? '230'}', 'Students'),
            const SizedBox(width: 8),
            _overviewStat('29h', 'All Time'),
          ],
        ),
        const SizedBox(height: 16),
        _overviewRow(Icons.access_time_rounded, 'Last update 22 January 2026'),
        _overviewRow(Icons.language_rounded, 'English, Khmer...'),
        const SizedBox(height: 16),
        const Text(
          'Description',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 6),
        Text(
          course['desc'] ??
              'Design beautiful and user-friendly interfaces from scratch.',
          style: TextStyle(fontSize: 12.5, color: Colors.grey.shade700),
        ),
      ],
    );
  }

  Widget _overviewStat(String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F5F8),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: _primaryColor,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _overviewRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 15, color: Colors.grey.shade500),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
          ),
        ],
      ),
    );
  }

  // ---- Q&A tab ----
  Widget _buildQnaTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
                height: 42,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F5F8),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.search_rounded,
                      color: Colors.grey.shade400,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'Search course Q&A...',
                          hintStyle: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade400,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 5),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryColor,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Ask', style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _qnaCard(
          'Sok Dara',
          'Lecture 1 · 2 days ago',
          'តើ UX និង UI ខុសគ្នាដូចម្តេច?',
          avatar: 'assets/images/men3.png',
        ),
        _qnaCard(
          'Vannak',
          'Lecture 3 · 1 day ago',
          'តើចាប់ផ្តើម wireframe ដូចម្តេច?',
          avatar: 'assets/images/men5.png',
        ),
        _qnaCard(
          'Maly',
          'Lecture 5 · 5 hours ago',
          'តើមានវិធីជ្រើសរើស font ល្អយ៉ាងណា?',
          avatar: 'assets/images/women2.png',
        ),
      ],
    );
  }

  Widget _qnaCard(String name, String meta, String question, {String? avatar}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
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
                radius: 12,
                backgroundColor: _primaryColor.withValues(alpha: 0.15),
                backgroundImage: avatar != null ? AssetImage(avatar) : null,
                child: avatar == null
                    ? Icon(Icons.person, size: 14, color: _primaryColor)
                    : null,
              ),
              const SizedBox(width: 8),
              Text(
                name,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                meta,
                style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(question, style: const TextStyle(fontSize: 12.5)),
        ],
      ),
    );
  }

  // ---- Notes tab ----
  Widget _buildNotesTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      children: [
        GestureDetector(
          onTap: () {},
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              border: Border.all(color: _primaryColor),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.add_circle_outline_rounded,
                  color: _primaryColor,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(
                  'Create note : 00:12:50',
                  style: TextStyle(color: _primaryColor, fontSize: 12.5),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade200),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: _primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '00:12:50',
                      style: TextStyle(fontSize: 10, color: _primaryColor),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Lecture 1 · 2 hours ago',
                    style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'ចំណាំ៖ ត្រូវពិនិត្យមើល contrast ពណ៌ម្តងទៀត មុននឹងបញ្ចប់ section នេះ។',
                style: TextStyle(fontSize: 12.5),
              ),
            ],
          ),
        ),
      ],
    );
  }
  // ---- Announcement tab ----
  final List<Map<String, dynamic>> _announcements = [
    {
      'title': 'Welcome to the course!',
      'isNew': true,
      'time': '3 days ago',
      'body':
          'សូមស្វាគមន៍មកកាន់ course នេះ! សូមពិនិត្យមើល Overview tab ដើម្បីដឹងពី requirement និង curriculum ទាំងមូលមុនចាប់ផ្តើមរៀន។',
    },
    {
      'title': 'New lesson added to Section 4',
      'isNew': false,
      'time': '1 day ago',
      'body':
          'ខ្ញុំបានបន្ថែម lesson ថ្មីក្នុង "Advanced techniques" ស្តីអំពី design tokens។ សូមពិនិត្យមើល Lesson tab ដើម្បីមើល content ថ្មី។',
    },
    {
      'title': 'Live Q&A session this weekend',
      'isNew': false,
      'time': '5 hours ago',
      'body':
          'ខ្ញុំនឹងធ្វើ live Q&A session ថ្ងៃសៅរ៍នេះ ម៉ោង 7PM ដើម្បីឆ្លើយសំណួរទាំងអស់។ Link នឹងផ្ញើនៅក្នុង email របស់អ្នក។',
    },
  ];

  Widget _buildAnnouncementTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xFFE8862C),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Row(
            children: [
              Icon(Icons.campaign_outlined, color: Colors.white, size: 18),
              SizedBox(width: 8),
              Text(
                'All Announcement',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ..._announcements.map((a) => _announcementCard(a)),
      ],
    );
  }

  Widget _announcementCard(Map<String, dynamic> a) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFCF2),
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  a['title'],
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
              if (a['isNew'] == true) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: _primaryColor,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'NEW',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Text(
                a['time'],
                style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            a['body'],
            style: TextStyle(fontSize: 12.5, color: Colors.grey.shade700),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              CircleAvatar(
                radius: 9,
                backgroundColor: _primaryColor,
                child: const Text(
                  'I',
                  style: TextStyle(color: Colors.white, fontSize: 10),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'Instructor',
                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---- Reviews tab ----
  final List<Map<String, dynamic>> _reviews = [
    {
      'name': 'Sok Dara',
      'rating': 5,
      'time': '1 day ago',
      'comment':
          'Course នេះពន្យល់ច្បាស់ណាស់ ជាពិសេស section wireframing។ Instructor ឆ្លើយសំណួរលឿន និងច្បាស់លាស់។',
      'likes': 12,
      'dislikes': 0,
      'avatar': 'assets/images/men3.png',
    },
    {
      'name': 'Chantha Lim',
      'rating': 4,
      'time': '1 week ago',
      'comment':
          'Content ល្អតែចង់បានឧទាហរណ៍បន្ថែមផ្នែក typography។ សរុបទៅពេញចិត្តណាស់។',
      'likes': 8,
      'dislikes': 1,
      'avatar': 'assets/images/men5.png',
    },
    {
      'name': 'Vannak',
      'rating': 5,
      'time': '2 weeks ago',
      'comment':
          'ជា course ដ៏ល្អសម្រាប់អ្នកចាប់ផ្តើមថ្មី។ Instructor ពន្យល់ស្រួលយល់ និងមាន example ជាក់ស្តែងច្រើន។',
      'likes': 15,
      'dislikes': 0,
      'avatar': 'assets/images/women3.png',
    },
    {
      'name': 'Maly',
      'rating': 4,
      'time': '3 weeks ago',
      'comment':
          'រៀនបានច្រើនណាស់! តែចង់ឲ្យ video ខ្លះបញ្ចេញសំឡេងច្បាស់ជាងមុន។',
      'likes': 6,
      'dislikes': 0,
      'avatar': 'assets/images/women2.png',
    },
  ];

  Widget _buildReviewsTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: _primaryColor,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: const Text(
            'Student Feedback',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: _primaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            'Reviews',
            style: TextStyle(
              color: _primaryColor,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          height: 42,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F5F8),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(Icons.search_rounded, color: Colors.grey.shade400, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search reviews',
                    hintStyle: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade400,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                  ),
                ),
              ),
              Icon(Icons.search_rounded, color: _primaryColor, size: 18),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ..._reviews.map((r) => _reviewCard(r)),
      ],
    );
  }

  Widget _reviewCard(Map<String, dynamic> r) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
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
                radius: 14,
                backgroundColor: _primaryColor.withValues(alpha: 0.15),
                backgroundImage:
                    r['avatar'] != null ? AssetImage(r['avatar']) : null,
                child: r['avatar'] == null
                    ? Icon(Icons.person, size: 16, color: _primaryColor)
                    : null,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      r['name'],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12.5,
                      ),
                    ),
                    Row(
                      children: List.generate(5, (i) {
                        return Icon(
                          i < r['rating']
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          size: 13,
                          color: Colors.amber,
                        );
                      }),
                    ),
                  ],
                ),
              ),
              Text(
                r['time'],
                style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(r['comment'], style: const TextStyle(fontSize: 12.5)),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.thumb_up_alt_outlined,
                  size: 14, color: Colors.grey.shade500),
              const SizedBox(width: 4),
              Text(
                '${r['likes']}',
                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
              ),
              const SizedBox(width: 14),
              Icon(Icons.thumb_down_alt_outlined,
                  size: 14, color: Colors.grey.shade500),
              const SizedBox(width: 4),
              Text(
                '${r['dislikes']}',
                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
              ),
              const Spacer(),
              Text(
                'Report',
                style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<Map<String, String>> _toolsForCourse(Map<String, dynamic> course) {
    final title = (course['title'] ?? '').toString().toLowerCase();

    if (title.contains('ui') || title.contains('ux') || title.contains('design')) {
      return [
        {'name': 'Figma', 'icon': 'assets/images/figma.png'},
        {'name': 'Adobe XD', 'icon': 'assets/images/xd.png'},
        {'name': 'Miro', 'icon': 'assets/images/miro.png'},
      ];
    }
    if (title.contains('web') || title.contains('development')) {
      return [
        {'name': 'Visual Studio Code', 'icon': 'assets/images/vs.png'},
        {'name': 'Chrome DevTools', 'icon': 'assets/images/chrome.png'},
        {'name': 'Git', 'icon': 'assets/images/git.png'},
      ];
    }
    if (title.contains('marketing')) {
      return [
        {'name': 'Canva', 'icon': 'assets/images/canva.png'},
        {'name': 'Google Analytics', 'icon': 'assets/images/google.png'},
        {'name': 'Mailchimp', 'icon': 'assets/images/mailchimp.png'},
      ];
    }
    if (title.contains('data')) {
      return [
        {'name': 'Jupyter Notebook', 'icon': 'assets/images/jupyter.png'},
        {'name': 'Google Colab', 'icon': 'assets/images/google_ab.png'},
      ];
    }

    // Fallback if the course title doesn't match any known category.
    return [
      {'name': 'Visual Studio Code', 'icon': 'assets/images/vscode.png'},
    ];
  }

  Widget _buildLearningToolsTab(Map<String, dynamic> course) {
    final tools = _toolsForCourse(course);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F5F8),
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: const Text(
            'All Tools use for course',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
        ),
        const SizedBox(height: 14),
        ...tools.map((t) => _toolTile(t)),
      ],
    );
  }

  Widget _toolTile(Map<String, String> tool) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: _primaryColor.withValues(alpha: 0.1),
            backgroundImage: AssetImage(tool['icon']!),
            onBackgroundImageError: (_, _) {},
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              tool['name']!,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ),
          OutlinedButton.icon(
            onPressed: () {},
            style: OutlinedButton.styleFrom(
              foregroundColor: _primaryColor,
              side: BorderSide(color: _primaryColor),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            icon: const Icon(Icons.download_rounded, size: 14),
            label: const Text('Download', style: TextStyle(fontSize: 11)),
          ),
        ],
      ),
    );
  }

  // ---- Simple placeholder for tabs not yet built out ----
  Widget _buildComingSoonTab(String label) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.hourglass_empty_rounded,
            size: 34,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 10),
          Text(
            '$label — coming soon',
            style: TextStyle(color: Colors.grey.shade500, fontSize: 12.5),
          ),
        ],
      ),
    );
  }
}
