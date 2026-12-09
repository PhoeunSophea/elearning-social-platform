import 'package:flutter/material.dart';

class InstructorDetailScreen extends StatelessWidget {
  final Map<String, dynamic>? instructorData;

  const InstructorDetailScreen({super.key, this.instructorData});

  @override
  Widget build(BuildContext context) {
    final String name = instructorData?['name'] ?? 'Toch Klin';
    final String email = instructorData?['email'] ?? 'instructor@example.com';
    final String avatar =
    instructorData?['avatar'] ?? 'assets/images/klin_teacher.png';
    final String bio = instructorData?['bio'] ??
        '';

    final List<Map<String, dynamic>> courses = [
      {
        'title': 'UX/UI Fundamentals',
        'category': null,
        'discount': '20% OFF',
        'students': '12.5K',
        'rating': '4.9',
        'price': '\$49.99',
        'image': 'assets/images/ux_ui.png',
      },
      {
        'title': 'Web Fullstack',
        'category': null,
        'discount': null,
        'students': '12.6K',
        'rating': '4.9',
        'price': '\$50.00',
        'image': 'assets/images/web_stack.png',
      },
      {
        'title': 'Backend',
        'category': null,
        'discount': '30% OFF',
        'students': '12K',
        'rating': '4.8',
        'price': '\$40.99',
        'image': 'assets/images/backend.png',
      },
      {
        'title': 'Desgin 3D',
        'category': null,
        'discount': null,
        'students': '12.5K',
        'rating': '4.9',
        'price': '\$41.99',
        'image': 'assets/images/3d.png',
      },
      {
      'title': 'Full-Stack React & Node',
      'category': null,
      'discount': '15% OFF',
      'students': '8.4K',
      'rating': '4.9',
      'price': '\$59.99',
      'image': 'assets/images/klin_course.png', 
    },

    {
      'title': 'REST API & Database Design',
      'category': null,
      'discount': null,
      'students': '10.2K',
      'rating': '4.8',
      'price': '\$45.00',
      'image': 'assets/images/api.png', 
    },
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Instructor Profile',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined, color: Colors.black87, size: 20),
            onPressed: () {},
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          children: [
            //  Profile Section ជាមួយ Cover Banner
            _buildHeaderProfileSection(name, email, avatar, bio),
            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                children: [
                  // Courses Section
                  _buildCoursesSection(courses),
                  const SizedBox(height: 20),

                  // Review & Comment Section
                  const StudentReviewSectionWidget(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- . Profile Header ជាមួយ Cover Photo & Modern Stats ---
  Widget _buildHeaderProfileSection(
    String name,
    String email,
    String avatar,
    String bio,
  ) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        // Background Banner Gradient
        Container(
          height: 110,
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0482D5), Color(0xFF00B4DB)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),

        // Main Card
        Container(
          margin: const EdgeInsets.only(top: 50, left: 16, right: 16),
          padding: const EdgeInsets.fromLTRB(16, 50, 16, 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 15,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            children: [
              Text(
                name,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 4),

              // ១. តួនាទី (ជួរលើ)
              Text(
                'Senior Full-Stack Web Instructor',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade700,
                ),
              ),
              const SizedBox(height: 2),

              // ២. Email (នៅពីក្រោម)
              Text(
                email,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade500,
                ),
              ),
              const SizedBox(height: 14),

              // Action Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0482D5),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    icon: const Icon(Icons.add_rounded, size: 16, color: Colors.white),
                    label: const Text(
                      'Follow',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton.icon(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.grey.shade300),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    icon: Icon(Icons.chat_bubble_outline_rounded, size: 15, color: Colors.grey.shade700),
                    label: Text(
                      'Message',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey.shade800),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Stat Row
              Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildStatItem('11', 'Courses', Icons.menu_book_rounded),
                    Container(height: 24, width: 1, color: Colors.grey.shade300),
                    _buildStatItem('15.2K', 'Students', Icons.people_alt_rounded),
                    Container(height: 24, width: 1, color: Colors.grey.shade300),
                    _buildStatItem('4.9 ★', 'Rating', Icons.star_rounded),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Bio Box
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  bio,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Colors.grey.shade700,
                    height: 1.45,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Overlapping Avatar
        Positioned(
          top: 15,
          child: Container(
            padding: const EdgeInsets.all(3),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 10,
                  offset: Offset(0, 4),
                )
              ],
            ),
            child: CircleAvatar(
              radius: 36,
              backgroundImage: AssetImage(avatar),
            ),
          ),
        ),
      ],
    );
  }

    Widget _buildStatItem(String value, String label, IconData icon) {
      return Column(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: const Color(0xFF0482D5)),
              const SizedBox(width: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
          ),
        ],
      );
    }

    // --- ២. Courses Section ---
    Widget _buildCoursesSection(List<Map<String, dynamic>> courses) {
      return Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Courses',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              TextButton(
                onPressed: () {},
                child: const Text(
                  'View All',
                  style: TextStyle(
                    color: Color(0xFF0482D5),
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: courses.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.78,
            ),
            itemBuilder: (context, index) {
              return _buildCourseCard(courses[index]);
            },
          ),
        ],
      );
    }

    Widget _buildCourseCard(Map<String, dynamic> course) {
      return Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        course['image'],
                        height: 95,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          height: 95,
                          color: Colors.grey.shade200,
                        ),
                      ),
                    ),
                    if (course['category'] != null)
                      Positioned(
                        top: 6,
                        left: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            course['category'],
                            style: const TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    if (course['discount'] != null)
                      Positioned(
                        top: 6,
                        right: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.orange,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            course['discount'],
                            style: const TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  course['title'],
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.people_alt_outlined,
                        size: 12, color: Colors.grey.shade600),
                    const SizedBox(width: 3),
                    Text(
                      course['students'],
                      style:
                          TextStyle(fontSize: 10.5, color: Colors.grey.shade600),
                    ),
                    const Spacer(),
                    const Icon(Icons.star_rounded, size: 13, color: Colors.amber),
                    const SizedBox(width: 2),
                    Text(
                      course['rating'],
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  course['price'],
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0482D5),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0482D5),
                    elevation: 0,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                    minimumSize: const Size(50, 26),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Buying',
                    style: TextStyle(fontSize: 10, color: Colors.white),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }
  }

// ---  Student Review Section Widget ---
class StudentReviewSectionWidget extends StatefulWidget {
  const StudentReviewSectionWidget({super.key});

  @override
  State<StudentReviewSectionWidget> createState() =>
      _StudentReviewSectionWidgetState();
}

class _StudentReviewSectionWidgetState
    extends State<StudentReviewSectionWidget> {
  final TextEditingController _commentController = TextEditingController();
  int _userRating = 5;

  final List<Map<String, dynamic>> _reviews = [
    {
      'username': 'Sonita',
      'avatar': 'assets/images/nita.png',
      'rating': 5,
      'comment':
          'មេរៀនល្អណាស់ បង្រៀនយល់ស្រួល និងមានអនុវត្តជាក់ស្តែង! recommend ខ្លាំង។',
      'time': '2 hours ago',
    },
    {
      'username': 'Maly ',
      'avatar': 'assets/images/minh.png',
      'rating': 4,
      'comment': 'ខ្លឹមសារមេរៀនល្អ បើមានឧទាហរណ៍បន្ថែមទៀតរឹតតែល្អ!',
      'time': '1 day ago',
    },
  ];

  void _submitComment() {
    if (_commentController.text.trim().isEmpty) return;

    setState(() {
      _reviews.insert(0, {
        'username': 'You (Student)',
        'avatar': 'assets/images/chea.png',
        'rating': _userRating,
        'comment': _commentController.text.trim(),
        'time': 'Just now',
      });
      _commentController.clear();
      _userRating = 5;
    });

    FocusScope.of(context).unfocus();
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Student Reviews',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              Text(
                '(${_reviews.length})',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Write Review Box
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Your Rating:',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    Row(
                      children: List.generate(5, (index) {
                        final starIndex = index + 1;
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _userRating = starIndex;
                            });
                          },
                          child: Padding(
                            padding: const EdgeInsets.only(left: 2.0),
                            child: Icon(
                              Icons.star_rounded,
                              size: 22,
                              color: starIndex <= _userRating
                                  ? Colors.amber
                                  : Colors.grey.shade300,
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                TextField(
                  controller: _commentController,
                  maxLines: 2,
                  style: const TextStyle(fontSize: 12.5),
                  decoration: InputDecoration(
                    hintText: 'Write your thoughts or feedback...',
                    hintStyle: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade400,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.all(10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Colors.grey.shade200),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFF0482D5)),
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton.icon(
                    onPressed: _submitComment,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0482D5),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    icon: const Icon(Icons.send_rounded,
                        size: 13, color: Colors.white),
                    label: const Text(
                      'Post Review',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Review List
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _reviews.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final review = _reviews[index];
              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 15,
                          backgroundColor: Colors.grey.shade200,
                          backgroundImage: AssetImage(review['avatar']),
                          
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              review['username'],
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Row(
                              children: [
                                Row(
                                  children: List.generate(
                                    5,
                                    (starIndex) => Icon(
                                      Icons.star_rounded,
                                      color: starIndex < review['rating']
                                          ? Colors.amber
                                          : Colors.grey.shade300,
                                      size: 11,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  review['time'],
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      review['comment'],
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}