import 'package:flutter/material.dart';
import 'package:elearning_social_mobile/features/auth/data/models/user.dart';

class StatsCard extends StatelessWidget {
  const StatsCard({super.key, required this.stats, this.error});

  final UserStats stats;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _statItem(
            error == null ? _compact(stats.posts) : '—',
            "Posts",
            Colors.blue[50]!,
            Icons.description_outlined,
            Colors.blue,
          ),
          _statItem(
            error == null ? _compact(stats.followers) : '—',
            "Followers",
            Colors.green[50]!,
            Icons.people_outline,
            Colors.green,
          ),
          _statItem(
            error == null ? _compact(stats.following) : '—',
            "Following",
            Colors.orange[50]!,
            Icons.person_outline,
            Colors.orange,
          ),
          _statItem(
            error == null ? _compact(stats.saved) : '—',
            "Saved",
            Colors.purple[50]!,
            Icons.bookmark_outline,
            Colors.purple,
          ),
        ],
      ),
    );
  }

  String _compact(int value) {
    if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
    if (value >= 10000) return '${(value / 1000).toStringAsFixed(1)}K';
    return value.toString();
  }

  Widget _statItem(
    String count,
    String label,
    Color bgColor,
    IconData icon,
    Color iconColor,
  ) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        const SizedBox(height: 8),
        Text(
          count,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11)),
      ],
    );
  }
}
