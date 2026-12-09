import 'package:flutter/material.dart';

class CourseDetailScreen extends StatelessWidget {
  final Map<String, dynamic> courseData;

  const CourseDetailScreen({super.key, required this.courseData});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> lessons =
        List<Map<String, dynamic>>.from(courseData['lessons'] ?? []);
    final List<String> tags = List<String>.from(courseData['tags'] ?? []);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Image & Video Banner (SafeArea + Card Rounded UI)
            SafeArea(
              top: true,
              bottom: false,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Stack(
                    children: [
                      Image.asset(
                        courseData['bannerImage'] ?? 'assets/images/chea.png',
                        height: 240,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0.5),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            CircleAvatar(
                              backgroundColor: Colors.black.withValues(alpha: 0.3),
                              child: IconButton(
                                icon: const Icon(Icons.arrow_back,
                                    color: Colors.white),
                                onPressed: () => Navigator.pop(context),
                              ),
                            ),
                            CircleAvatar(
                              backgroundColor: Colors.black.withValues(alpha: 0.3),
                              child: IconButton(
                                icon: const Icon(Icons.bookmark_border,
                                    color: Colors.white),
                                onPressed: () {},
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Positioned.fill(
                        child: Center(
                          child: CircleAvatar(
                            radius: 28,
                            backgroundColor: Colors.blue,
                            child: Icon(Icons.play_arrow,
                                color: Colors.white, size: 32),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Main Content Area
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tags Row
                  if (tags.isNotEmpty) ...[
                    Row(
                      children: tags
                          .map((tag) => Container(
                                margin: const EdgeInsets.only(right: 8),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  tag,
                                  style: TextStyle(
                                    color: Colors.blue.shade700,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ))
                          .toList(),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Course Title
                  Text(
                    courseData['title'] ?? 'Course Title',
                    style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87),
                  ),
                  const SizedBox(height: 10),

                  // Instructor Info Row
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundImage: AssetImage(
                          courseData['instructorAvatar'] ??
                              'assets/images/chea.png',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        courseData['instructor'] ?? 'Instructor Name',
                        style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: Colors.black87),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Rating & Students Count
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 18),
                      const SizedBox(width: 4),
                      Text(
                        '${courseData['rating'] ?? '0.0'} Ratings',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        '(${courseData['students'] ?? '0'} Students)',
                        style: const TextStyle(color: Colors.grey, fontSize: 14),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Description Paragraph
                  if (courseData['description'] != null) ...[
                    Text(
                      courseData['description'],
                      style: TextStyle(
                          color: Colors.grey.shade700,
                          fontSize: 14,
                          height: 1.4),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Badges Row
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade600,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'CONTENT',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _buildInfoBadge(
                          courseData['sectionsCount'] ?? '12 Sections'),
                      const SizedBox(width: 8),
                      _buildInfoBadge(
                          courseData['lessonsCount'] ?? '${lessons.length} Lessons'),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // All Content Dropdown Header
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'All content',
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87),
                        ),
                        Icon(Icons.keyboard_arrow_down,
                            color: Colors.black54, size: 24),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Lessons List Display
                  ...lessons.map((lesson) => Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: _buildLessonItem(
                          title: lesson['title'] ?? '',
                          type: lesson['type'] ?? '',
                          duration: lesson['duration'] ?? '',
                          assetImage: lesson['assetImage'] ??
                              'assets/images/lock_icon.png',
                          isLocked: lesson['isLocked'] ?? true,
                        ),
                      )),

                  const SizedBox(height: 12),

                  // Bottom Price & Enroll Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Current Price',
                                style: TextStyle(
                                    color: Colors.grey, fontSize: 12)),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Text(
                                  courseData['price'] ?? '\$0.00',
                                  style: const TextStyle(
                                      color: Colors.blue,
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(width: 8),
                                if (courseData['oldPrice'] != null)
                                  Text(
                                    courseData['oldPrice'],
                                    style: const TextStyle(
                                        color: Colors.grey,
                                        fontSize: 14,
                                        decoration:
                                            TextDecoration.lineThrough),
                                  ),
                              ],
                            ),
                          ],
                        ),
                        ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 24, vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                            elevation: 2,
                          ),
                          child: const Text('Enroll Now',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15)),
                        ),
                      ],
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

  Widget _buildInfoBadge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Text(
        text,
        style: const TextStyle(
            color: Colors.black87,
            fontSize: 12,
            fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildLessonItem({
    required String title,
    required String type,
    required String duration,
    required String assetImage,
    required bool isLocked,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Circular Image for Lesson Item
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isLocked ? Colors.grey.shade100 : Colors.blue.shade50,
              shape: BoxShape.circle,
            ),
            child: ClipOval(
              child: Image.asset(
                assetImage,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(
                    isLocked ? Icons.lock_outline : Icons.play_arrow,
                    color: isLocked ? Colors.grey : Colors.blue,
                    size: 20,
                  );
                },
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 15,
                      fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 3),
                Text(
                  type,
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: isLocked ? Colors.grey.shade100 : Colors.blue.shade50,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: isLocked
                      ? Colors.grey.shade300
                      : Colors.blue.shade200),
            ),
            child: Text(
              duration,
              style: TextStyle(
                color: isLocked ? Colors.grey.shade700 : Colors.blue.shade700,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}