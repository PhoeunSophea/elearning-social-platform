import 'package:flutter/material.dart';
import 'package:elearning_social_mobile/features/home/presentation/screen/course_detail_screen.dart';
import 'package:lottie/lottie.dart';
import 'package:elearning_social_mobile/features/home/presentation/screen/instructor_detail_screen.dart';
import 'game_tab.dart';
import 'my_learning_tab.dart';

class CourseTab extends StatefulWidget {
  const CourseTab({super.key});

  @override
  State<CourseTab> createState() => _CourseTabState();
}

class _CourseTabState extends State<CourseTab> {
  static const Color _primaryColor = Color.fromARGB(255, 4, 130, 213);
  static const Color _purple = Color(0xFF6C5CE7);

  int _topTabIndex = 0;
  String _selectedCategory = 'All';
  final int _bannerIndex = 0;

  final List<String> _categories = [
    'All',
    'Design',
    'Mobile App',
    'Marketing',
    'IT',
  ];

  // បន្ថែមទិន្នន័យ price, oldPrice, sectionsCount, និង lessons ទៅក្នុង _courses
  final List<Map<String, dynamic>> _courses = [
    {
      'badge': 'Bestseller',
      'badgeColor': const Color(0xFFFFC107),
      'gradient': [const Color(0xFF6C5CE7), const Color(0xFF00CFFF)],
      'icon': Icons.design_services_outlined,
      'image': 'assets/images/klin_course.png',
      'bannerImage': 'assets/images/klin_course.png',
      'instructor': 'Toch Klin',
      'instructorAvatar': 'assets/images/klin_teacher.png',
      'title': 'Full-Stack Web',
      'desc': 'Master frontend and backend development from scratch',
      'rating': 4.8,
      'reviews': '2.4k',
      'students': '2.4k',
      'lessonsCount': '12 Lessons',
      'sectionsCount': '12 Sections',
      'price': '\$59.99',
      'oldPrice': '\$99.00',
      'tags': ['IT', 'Beginner'],
      'tagColors': [const Color(0xFFEDE9FE), Colors.grey.shade200],
      'lessons': [
        {
          'title': 'HTML5 & CSS3 Basics',
          'duration': '10:00',
          'type': 'Video • 10 mins',
          'assetImage': 'assets/images/html.png',
          'isLocked': false,
        },
        {
          'title': 'JavaScript Fundamentals',
          'duration': '25:00',
          'type': 'Video • 25 mins',
          'assetImage': 'assets/images/js.png',
          'isLocked': true,
        },
        {
          'title': 'React.js State & Props',
          'duration': '35:00',
          'type': 'Video • 35 mins',
          'assetImage': 'assets/images/react.png',
          'isLocked': true,
        },
        {
          'title': 'Node.js & Express API',
          'duration': '40:00',
          'type': 'Video • 40 mins',
          'assetImage': 'assets/images/nodejs.png',
          'isLocked': true,
        },
      ],
    },
    {
      'badge': 'Full Course',
      'badgeColor': const Color(0xFF6C5CE7),
      'gradient': [const Color(0xFF1E3C72), const Color(0xFF2A5298)],
      'icon': Icons.bar_chart_rounded,
      'image': 'assets/images/chea.png',
      'bannerImage': 'assets/images/chea.png',
      'instructor': 'Mr Chea',
      'instructorAvatar': 'assets/images/chea_teacher.png',
      'title': 'UI/UX Design Masterclass',
      'desc': 'Learn modern UI/UX design from scratch',
      'rating': 4.7,
      'reviews': '1.8k',
      'students': '1.8k',
      'lessonsCount': '14 Lessons',
      'sectionsCount': '12 Sections',
      'price': '\$49.99',
      'oldPrice': '\$89.00',
      'tags': ['Design', 'Intermediate'],
      'tagColors': [const Color(0xFFD1F2E0), Colors.grey.shade200],
      'lessons': [
        {
          'title': 'Introduction to UI/UX',
          'duration': 'Preview',
          'type': 'Video • 5 mins',
          'assetImage': 'assets/images/play_icon.png',
          'isLocked': false,
        },
        {
          'title': 'Color Theory & Psychology',
          'duration': '15:00',
          'type': 'Video • 15 mins',
          'assetImage': 'assets/images/lock_icon.png',
          'isLocked': true,
        },
        {
          'title': 'Typography Basics',
          'duration': '12:30',
          'type': 'Video • 12 mins',
          'assetImage': 'assets/images/lock_icon.png',
          'isLocked': true,
        },
        {
          'title': 'Figma Auto Layout Master',
          'duration': '30:00',
          'type': 'Video • 30 mins',
          'assetImage': 'assets/images/lock_icon.png',
          'isLocked': true,
        },
      ],
    },
    {
      'badge': '25% OFF',
      'badgeColor': Colors.orange,
      'gradient': [const Color(0xFF11998E), const Color(0xFF38EF7D)],
      'icon': Icons.laptop_chromebook,
      'image': 'assets/images/dymond_teacher.png',
      'bannerImage': 'assets/images/dymond_teacher.png',
      'instructor': 'Kong Dymond',
      'instructorAvatar': 'assets/images/dymond_profile.png',
      'title': 'Java Development',
      'desc':
          'Learn Java programming from beginner to advanced with practical projects.',
      'rating': 4.6,
      'reviews': '980',
      'students': '980',
      'lessonsCount': '9 Lessons',
      'sectionsCount': '8 Sections',
      'price': '\$39.99',
      'oldPrice': '\$69.00',
      'tags': ['Java', 'Beginner'],
      'tagColors': [const Color(0xFFD1F2E0), Colors.grey.shade200],
      'lessons': [
        {
          'title': 'Java Syntax & Variables',
          'duration': '15:00',
          'type': 'Video • 15 mins',
          'assetImage': 'assets/images/play_icon.png',
          'isLocked': false,
        },
        {
          'title': 'OOP Concepts in Java',
          'duration': '40:00',
          'type': 'Video • 40 mins',
          'assetImage': 'assets/images/lock_icon.png',
          'isLocked': true,
        },
        {
          'title': 'Java Collections Framework',
          'duration': '30:00',
          'type': 'Video • 30 mins',
          'assetImage': 'assets/images/lock_icon.png',
          'isLocked': true,
        },
      ],
    },
    {
      'badge': null,
      'gradient': [const Color(0xFF0F2027), const Color(0xFF2C5364)],
      'icon': Icons.code,
      'image': 'assets/images/sal_teacher.png',
      'bannerImage': 'assets/images/sal_teacher.png',
      'instructor': 'Sang Visal',
      'instructorAvatar': 'assets/images/sal_teacher.png',
      'title': 'Backend',
      'desc': 'Master backend and frontend coding',
      'rating': 4.9,
      'reviews': '3.1k',
      'students': '3.1k',
      'lessonsCount': '20 Lessons',
      'sectionsCount': '15 Sections',
      'price': '\$69.99',
      'oldPrice': '\$119.00',
      'tags': ['IT', 'Advanced'],
      'tagColors': [const Color(0xFFFFF3CD), Colors.grey.shade200],
      'lessons': [
        {
          'title': 'REST API Architecture',
          'duration': '20:00',
          'type': 'Video • 20 mins',
          'assetImage': 'assets/images/play_icon.png',
          'isLocked': false,
        },
        {
          'title': 'Database Schema Design',
          'duration': '45:00',
          'type': 'Video • 45 mins',
          'assetImage': 'assets/images/lock_icon.png',
          'isLocked': true,
        },
        {
          'title': 'JWT Authentication & Security',
          'duration': '35:00',
          'type': 'Video • 35 mins',
          'assetImage': 'assets/images/lock_icon.png',
          'isLocked': true,
        },
      ],
    },
  ];

  final List<Map<String, dynamic>> _instructors = [
    {
      'name': 'Toch Klin',
      'role': 'Full-Stack Web ',
      'courses': 11,
      'rating': 4.9,
      'image': 'assets/images/klin_teacher.png',
    },
    {
      'name': 'Mr Chea',
      'role': 'Lead UX Designer',
      'courses': 12,
      'rating': 4.8,
      'image': 'assets/images/chea_teacher.png',
    },
    {
      'name': 'Sang Visal ',
      'role': 'Backend',
      'courses': 10,
      'rating': 4.8,
      'image': 'assets/images/sal_teacher.png',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTopTabs(),
              const SizedBox(height: 16),
              Expanded(
                child: _topTabIndex == 2
                    ? const GameTab()
                    : _topTabIndex == 1
                    ? const MyLearningTab()
                    : SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildCategoryChips(),
                            const SizedBox(height: 14),
                            _buildSearchBar(),
                            const SizedBox(height: 16),
                            _buildFeaturedBanner(),
                            const SizedBox(height: 24),
                            _buildSectionHeader('Featured Courses'),
                            const SizedBox(height: 12),
                            _buildCoursesGrid(_courses.take(2).toList()),
                            const SizedBox(height: 24),
                            _buildSectionHeader('Featured Instructors'),
                            const SizedBox(height: 12),
                            _buildInstructorsRow(),
                            const SizedBox(height: 24),
                            _buildCoursesGrid(_courses.skip(2).toList()),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Top segmented tabs
  Widget _buildTopTabs() {
    final tabs = ['Courses', 'My Learning', 'Game'];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F5F8),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: List.generate(tabs.length, (i) {
          final isActive = _topTabIndex == i;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _topTabIndex = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isActive ? _primaryColor : Colors.transparent,
                  borderRadius: BorderRadius.circular(26),
                ),
                alignment: Alignment.center,
                child: Text(
                  tabs[i],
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

  // Category filter chips
  Widget _buildCategoryChips() {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 2),
        itemCount: _categories.length,
        separatorBuilder: (context, i) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final cat = _categories[i];
          final isActive = _selectedCategory == cat;
          return GestureDetector(
            onTap: () => setState(() => _selectedCategory = cat),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: isActive ? _primaryColor : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isActive ? _primaryColor : Colors.grey.shade300,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                cat,
                style: TextStyle(
                  color: isActive ? Colors.white : Colors.grey.shade700,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // Search bar + Filter
  Widget _buildSearchBar() {
    return Row(
      children: [
        Expanded(
          child: Container(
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
                Icon(
                  Icons.search_rounded,
                  color: Colors.grey.shade400,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search courses...',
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
          ),
        ),
        const SizedBox(width: 10),
        GestureDetector(
          onTap: () {},
          child: Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: _primaryColor,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: _primaryColor.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: const [
                Icon(Icons.tune_rounded, size: 18, color: Colors.white),
                SizedBox(width: 6),
                Text(
                  'Filter',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // Featured banner
  Widget _buildFeaturedBanner() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [_purple, _primaryColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('🔥', style: TextStyle(fontSize: 12)),
                          SizedBox(width: 4),
                          Text(
                            'Featured',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Upgrade your skills\nwith top courses',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Explore Now',
                            style: TextStyle(
                              color: _purple,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Icon(Icons.arrow_forward, color: _purple, size: 16),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 120,
                height: 120,
                child: Lottie.asset(
                  'assets/animations/study.json',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(
                      Icons.laptop_mac_rounded,
                      color: Colors.white.withValues(alpha: 0.85),
                      size: 64,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(3, (i) {
            final active = i == _bannerIndex;
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: active ? 18 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: active ? _primaryColor : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(3),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
        Text(
          'View All',
          style: TextStyle(
            color: _primaryColor,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  // Course cards grid
  Widget _buildCoursesGrid(List<Map<String, dynamic>> courses) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: courses.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.62,
      ),
      itemBuilder: (context, i) => _buildCourseCard(courses[i]),
    );
  }

  //  បោះ courseData ទៅឱ្យ CourseDetailScreen
  Widget _buildCourseCard(Map<String, dynamic> course) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CourseDetailScreen(
              courseData: course, // បោះ Data នៃ Card ដែលបានចុចទៅ Detail Screen
            ),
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
                  child: course['image'] != null
                      ? Image.asset(
                          course['image'],
                          height: 110,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        )
                      : Container(
                          height: 110,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: course['gradient'],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: Icon(
                            course['icon'],
                            color: Colors.white.withValues(alpha: 0.9),
                            size: 40,
                          ),
                        ),
                ),
                if (course['badge'] != null)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: course['badgeColor'] ?? _primaryColor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        course['badge'],
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color:
                              course['badgeColor'] == Colors.orange ||
                                  course['badgeColor'] ==
                                      const Color(0xFFFFC107)
                              ? Colors.black87
                              : Colors.white,
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.bookmark_border,
                      size: 15,
                      color: Colors.black54,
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
                        radius: 12,
                        backgroundColor: Colors.transparent,
                        backgroundImage: AssetImage(course['instructorAvatar']),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          course['instructor'],
                          style: TextStyle(
                            color: Colors.grey.shade700,
                            fontSize: 13,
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
                      fontSize: 14,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    course['desc'],
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 14),
                      const SizedBox(width: 3),
                      Text(
                        '${course['rating']} (${course['reviews']})',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '${course['lessonsCount'] ?? '${course['lessons']} Lessons'}',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: List.generate(course['tags'].length, (i) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: course['tagColors'][i],
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            course['tags'][i],
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Instructors
  Widget _buildInstructorsRow() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _instructors.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 0.62,
      ),
      itemBuilder: (context, i) => _buildInstructorCard(_instructors[i]),
    );
  }

  Widget _buildInstructorCard(Map<String, dynamic> ins) {
    return GestureDetector(
      onTap: () {
        // ហៅទៅកាន់ InstructorDetailScreen ពេលចុចលើ Card គ្រូ
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => InstructorDetailScreen(
              instructorData: {
                'name': ins['name'],
                'title': ins['role'],
                'avatar': ins['image'],
                'rating': ins['rating'].toString(),
                'coursesCount': ins['courses'],
                'studentsCount': '2.5k', 
                'bio': 'Full-Stack Web Developer & Instructor with 5+ years of experience.',
                'courses':
                    _courses, 
              },
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: Colors.grey.shade200,
                  backgroundImage: ins['image'] != null
                      ? AssetImage(ins['image']) as ImageProvider
                      : null,
                  child: ins['image'] == null
                      ? const Icon(Icons.person, color: Colors.grey, size: 18)
                      : null,
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: const Color.fromARGB(255, 15, 87, 212),
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Follow',
                    style: TextStyle(
                      color: _primaryColor,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              ins['name'],
              style: const TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              ins['role'],
              style: TextStyle(fontSize: 9, color: Colors.grey.shade600),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F5F8),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '${ins['courses']}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                          ),
                        ),
                        const Text(
                          'Courses',
                          style: TextStyle(fontSize: 7, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F5F8),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '${ins['rating']}⭐',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                          ),
                        ),
                        const Text(
                          'Rating',
                          style: TextStyle(fontSize: 7, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Center(
              child: Text(
                'View Profile',
                style: TextStyle(
                  color: _primaryColor,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
