import 'package:flutter/material.dart';
import 'package:elearning_social_mobile/features/home/presentation/screen/lesson_player_screen.dart';

class MyLearningTab extends StatefulWidget {
  const MyLearningTab({super.key});

  @override
  State<MyLearningTab> createState() => _MyLearningTabState();
}

class _MyLearningTabState extends State<MyLearningTab> {
  static const Color _primaryColor = Color.fromARGB(255, 4, 130, 213);
  static const Color _purple = Color(0xFF6C5CE7);

  int _filterIndex = 0; // 0 = All, 1 = Ongoing, 2 = Completed
  final List<String> _filters = ['All', 'Ongoing', 'Completed'];

  // Mock data — courses the user is currently enrolled in, with progress.
  final List<Map<String, dynamic>> _myCourses = [
    {
      'title': 'UI/UX Design',
      'instructor': 'Mr Chea',
      'instructorAvatar': 'assets/images/chea_teacher.png',
      'image': 'assets/images/uxui.png',
      'gradient': [const Color(0xFF6C5CE7), const Color(0xFF00CFFF)],
      'icon': Icons.design_services_outlined,
      'progress': 0.0,
      'lessonsDone': 0,
      'lessonsTotal': 12,
    },
    {
      'title': 'Web Development',
      'instructor': 'Toch Klin',
      'instructorAvatar': 'assets/images/klin_teacher.png',
      'image': 'assets/images/web.png',
      'gradient': [const Color(0xFF1E3C72), const Color(0xFF2A5298)],
      'icon': Icons.code_rounded,
      'progress': 0.75,
      'lessonsDone': 9,
      'lessonsTotal': 12,
    },
    {
      'title': 'Digital Marketing',
      'instructor': 'Sok Lyheng',
      'instructorAvatar': 'assets/images/lyheng.png',
      'image': 'assets/images/digital.png',
      'gradient': [const Color(0xFF11998E), const Color(0xFF38EF7D)],
      'icon': Icons.campaign_rounded,
      'progress': 0.3,
      'lessonsDone': 4,
      'lessonsTotal': 14,
    },
    {
      'title': 'Data Science',
      'instructor': 'Seth Kanha',
      'instructorAvatar': 'assets/images/kanha.png',
      'image': 'assets/images/data_science.png',
      'gradient': [const Color(0xFF0F2027), const Color(0xFF2C5364)],
      'icon': Icons.bar_chart_rounded,
      'progress': 1.0,
      'lessonsDone': 16,
      'lessonsTotal': 16,
    },
  ];

  List<Map<String, dynamic>> get _filteredCourses {
    if (_filterIndex == 1) {
      return _myCourses
          .where((c) => c['progress'] > 0 && c['progress'] < 1)
          .toList();
    }
    if (_filterIndex == 2) {
      return _myCourses.where((c) => c['progress'] >= 1).toList();
    }
    return _myCourses;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(top: 4, bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildProgressBanner(),
          const SizedBox(height: 16),
          _buildFilterTabs(),
          const SizedBox(height: 14),
          _buildSearchBar(),
          const SizedBox(height: 20),
          _buildSectionHeader('${_filteredCourses.length} Courses'),
          const SizedBox(height: 12),
          _buildCoursesGrid(),
        ],
      ),
    );
  }

  // "Keep going, Learner! 75% of weekly goal" banner
  // "Keep going, Learner! 75% of weekly goal" banner
  Widget _buildProgressBanner() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Image.asset(
              'assets/images/banner_learning.png',
              width: double.infinity,
              height: 160,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                width: double.infinity,
                height: 160,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [_purple, _primaryColor],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
            ),
          ),
         
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
                  'Keep going, Learner! 🚀',
                  style: TextStyle(
                    color: Colors.grey.shade800,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  "You're doing great!",
                  style: TextStyle(
                    color: Colors.black87,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text(
                      '75%',
                      style: TextStyle(
                        color: _primaryColor,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'of your weekly goal',
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: 160,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: 0.75,
                      minHeight: 6,
                      backgroundColor: Colors.grey.shade300,
                      valueColor: AlwaysStoppedAnimation(_primaryColor),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // All / Ongoing / Completed segmented tabs
  Widget _buildFilterTabs() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F5F8),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: List.generate(_filters.length, (i) {
          final isActive = _filterIndex == i;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _filterIndex = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isActive ? _primaryColor : Colors.transparent,
                  borderRadius: BorderRadius.circular(26),
                ),
                alignment: Alignment.center,
                child: Text(
                  _filters[i],
                  style: TextStyle(
                    color: isActive ? Colors.white : Colors.grey.shade600,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(Icons.search_rounded, color: Colors.grey.shade400, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search your courses...',
                hintStyle: TextStyle(
                  color: Colors.grey.shade400,
                  fontSize: 14,
                ),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
    );
  }

  Widget _buildCoursesGrid() {
    final courses = _filteredCourses;

    if (courses.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Center(
          child: Text(
            'No courses here yet.',
            style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
          ),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: courses.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.6,
      ),
      itemBuilder: (context, i) => _buildCourseCard(courses[i]),
    );
  }

  Widget _buildCourseCard(Map<String, dynamic> course) {
    final double progress = course['progress'];
    final bool isDone = progress >= 1.0;
    final bool isStarted = progress > 0 && progress < 1.0;

    String buttonLabel;
    IconData buttonIcon;
    if (isDone) {
      buttonLabel = 'Certificate';
      buttonIcon = Icons.emoji_events_rounded;
    } else if (isStarted) {
      buttonLabel = 'Continue';
      buttonIcon = Icons.play_arrow_rounded;
    } else {
      buttonLabel = 'Start Learning';
      buttonIcon = Icons.play_circle_outline_rounded;
    }

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => LessonPlayerScreen(courseData: course),
          ),
        );
      },
      child: Container(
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
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                    child: Image.asset(
                    course['image'],
                    height: 120,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      height: 120,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: course['gradient'],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        course['icon'],
                        color: Colors.white.withValues(alpha: 0.9),
                        size: 32,
                      ),
                    ),
                  ),
                ),
                if (isDone)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'DONE',
                        style: TextStyle(
                          fontSize: 8,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 10,
                        backgroundColor: Colors.grey.shade200,
                        backgroundImage: AssetImage(
                          course['instructorAvatar'],
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          course['instructor'],
                          style: TextStyle(
                            color: Colors.grey.shade700,
                            fontSize: 11,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    course['title'],
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${(progress * 100).round()}%',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: isDone ? Colors.green : _primaryColor,
                        ),
                      ),
                      Text(
                        '${course['lessonsDone']}/${course['lessonsTotal']} Lessons',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 5,
                      backgroundColor: Colors.grey.shade200,
                      valueColor: AlwaysStoppedAnimation(
                        isDone ? Colors.green : _primaryColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                LessonPlayerScreen(courseData: course),
                          ),
                        );
                      },
                      icon: Icon(buttonIcon, size: 14),
                      label: Text(
                        buttonLabel,
                        style: const TextStyle(fontSize: 11),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isDone
                            ? Colors.amber.shade600
                            : _primaryColor,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}