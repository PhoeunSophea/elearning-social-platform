import 'package:flutter/material.dart';

class StatsCard extends StatelessWidget {
  const StatsCard({super.key});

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
            "128",
            "Posts",
            Colors.blue[50]!,
            Icons.description_outlined,
            Colors.blue,
          ),
          _statItem(
            "12.5K",
            "Followers",
            Colors.green[50]!,
            Icons.people_outline,
            Colors.green,
          ),
          _statItem(
            "520",
            "Following",
            Colors.orange[50]!,
            Icons.person_outline,
            Colors.orange,
          ),
          _statItem(
            "48",
            "Saved",
            Colors.purple[50]!,
            Icons.bookmark_outline,
            Colors.purple,
          ),
        ],
      ),
    );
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
