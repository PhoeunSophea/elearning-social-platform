import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:elearning_social_mobile/core/storage/secure_storage.dart';
import 'package:elearning_social_mobile/features/auth/presentation/screen/login_screen.dart';
import 'package:elearning_social_mobile/features/home/presentation/widget/tabs/course_tab.dart';
import 'package:elearning_social_mobile/features/home/presentation/widget/tabs/home_tab.dart';
import 'package:elearning_social_mobile/features/home/presentation/widget/tabs/music_tab.dart';
import 'package:elearning_social_mobile/features/home/presentation/widget/tabs/profile_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color _primaryColor = Color.fromARGB(255, 4, 130, 213);

  int _currentIndex = 0;

  // ១. បង្កើត GlobalKey សម្រាប់ចូលទៅកាន់ HomeTabState
  final GlobalKey<HomeTabState> _homeTabKey = GlobalKey<HomeTabState>();

  final ScrollController _scrollController = ScrollController();
  bool _isBottomNavVisible = true;

  late final List<Widget> _tabs;

  @override
  void initState() {
    super.initState();
    
   
    _tabs = [
      HomeTab(
        key: _homeTabKey,
        scrollController: _scrollController,
        onLogout: () => _handleLogout(context),
      ),
      const CourseTab(),
      const MusicTab(),
      const ProfileTab(),
    ];
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _handleLogout(BuildContext context) async {
    await SecureStorage().clearAll();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

 @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      extendBody: true,
      body: NotificationListener<UserScrollNotification>(
        onNotification: (notification) {
          
          if (notification.direction == ScrollDirection.reverse) {
            if (_isBottomNavVisible) {
              setState(() => _isBottomNavVisible = false);
            }
          } else if (notification.direction == ScrollDirection.forward) {
            if (!_isBottomNavVisible) {
              setState(() => _isBottomNavVisible = true);
            }
          }
          return false;
        },
        child: IndexedStack(
          index: _currentIndex,
          children: _tabs,
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }
  
 
  void refreshHomeTab() {
    _homeTabKey.currentState?.refreshPosts();
  }


  // ignore: unused_element
  PreferredSizeWidget _buildppBar(BuildContext context) {
   
    if (_currentIndex == 3) {
      return AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          "My Profile", 
          style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold)
        ),
     
        actions: [
          IconButton(icon: const Icon(Icons.edit, color: Colors.black), onPressed: () {}),
          IconButton(icon: const Icon(Icons.more_horiz, color: Colors.black), onPressed: () {}),
          const SizedBox(width: 8),
        ],
      );
    } else {
      // សម្រាប់ Tab ផ្សេងទៀត (Home, Course, Music) ប្រើ AppBar ដែលមាន Logo
      return AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 12,
        title: _buildBrand(),
        actions: [
          IconButton(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            constraints: const BoxConstraints(),
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.search, color: Colors.black),
            onPressed: () {},
          ),
          IconButton(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            constraints: const BoxConstraints(),
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.notifications_outlined, color: Colors.black),
            onPressed: () {},
          ),
          IconButton(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            constraints: const BoxConstraints(),
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.logout, color: Colors.black),
            onPressed: () => _handleLogout(context),
          ),
          const SizedBox(width: 8),
        ],
      );
    }
  }

  Widget _buildBrand() {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Image.asset(
            'assets/images/logo.png',
            errorBuilder: (context, error, stackTrace) {
              return const Icon(Icons.school, size: 20, color: _primaryColor);
            },
          ),
        ),
        const SizedBox(width: 10),
        const Text(
          'E-Learning Social Platform',
          style: TextStyle(
            color: _primaryColor,
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomNav() {
    return AnimatedSlide(
      offset: _isBottomNavVisible ? Offset.zero : const Offset(0, 1.0),
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 22),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.10),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: MediaQuery.removePadding(
              context: context,
              removeBottom: true,
              child: BottomNavigationBar(
                currentIndex: _currentIndex,
                onTap: (index) => setState(() => _currentIndex = index),
                type: BottomNavigationBarType.fixed,
                backgroundColor: Colors.white,
                elevation: 0,
                selectedItemColor: _primaryColor,
                unselectedItemColor: Colors.black45,
                selectedFontSize: 11,
                unselectedFontSize: 11,
                showUnselectedLabels: true,
                selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, height: 1.6),
                unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, height: 1.6),
                items: const [
                  BottomNavigationBarItem(icon: Padding(padding: EdgeInsets.only(bottom: 2), child: Icon(Icons.home_outlined)), activeIcon: Padding(padding: EdgeInsets.only(bottom: 2), child: Icon(Icons.home_rounded)), label: 'Home'),
                  BottomNavigationBarItem(icon: Padding(padding: EdgeInsets.only(bottom: 2), child: Icon(Icons.menu_book_outlined)), activeIcon: Padding(padding: EdgeInsets.only(bottom: 2), child: Icon(Icons.menu_book_rounded)), label: 'Course'),
                  BottomNavigationBarItem(icon: Padding(padding: EdgeInsets.only(bottom: 2), child: Icon(Icons.music_note_outlined)), activeIcon: Padding(padding: EdgeInsets.only(bottom: 2), child: Icon(Icons.music_note_rounded)), label: 'Music'),
                  BottomNavigationBarItem(icon: Padding(padding: EdgeInsets.only(bottom: 2), child: Icon(Icons.person_outline)), activeIcon: Padding(padding: EdgeInsets.only(bottom: 2), child: Icon(Icons.person_rounded)), label: 'Profile'),
                ],
              ),
            ),
          ),
      ),
    );
  }
}
