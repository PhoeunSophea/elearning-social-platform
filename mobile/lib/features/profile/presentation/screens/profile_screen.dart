import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:elearning_social_mobile/features/auth/presentation/providers/profile_provider.dart';
import 'package:elearning_social_mobile/features/profile/presentation/widgets/posts_grid.dart';
import 'package:elearning_social_mobile/features/profile/presentation/widgets/story_highlights.dart';
import '../widgets/profile_header.dart';
import '../widgets/stats_card.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    // ហៅ API ភ្លាមពេល screen នេះបើក
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProfileProvider>().loadProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Consumer<ProfileProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.currentUser == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.errorMessage != null && provider.currentUser == null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('មានបញ្ហា: ${provider.errorMessage}'),
                  TextButton(
                    onPressed: () => provider.loadProfile(),
                    child: const Text('ព្យាយាមម្តងទៀត'),
                  ),
                ],
              ),
            );
          }

          final user = provider.currentUser;

          return SingleChildScrollView(
            child: Column(
              children: [
                ProfileHeader(user: user),   // ត្រូវពិនិត្យ ProfileHeader ថាទទួល param user
                StatsCard(),
                StoryHighlights(),
                PostsGrid(),
              ],
            ),
          );
        },
      ),
    );
  }
}