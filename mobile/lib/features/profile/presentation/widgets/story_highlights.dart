import 'package:flutter/material.dart';

class StoryHighlights extends StatelessWidget {
  const StoryHighlights({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Story Highlights",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                Text(
                  "View all",
                  style: TextStyle(
                    color: Colors.blue[700],
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 90,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _highlightItem(
                  "Travel",
                  "assets/images/airpot.png",
                  Icons.flight,
                ),
                _highlightItem(
                  "Work",
                  "assets/images/dymond_work.png",
                  Icons.work,
                ),
                _highlightItem(
                  "Music",
                  "assets/images/music.png",
                  Icons.music_note,
                ),
                _highlightItem(
                  "Nature",
                  "assets/images/Nature.png",
                  Icons.nature,
                ),
                _addHighlightButton(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _highlightItem(String label, String imagePath, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: CircleAvatar(
                  radius: 26,
                  backgroundImage: AssetImage(imagePath),
                ),
              ),
              CircleAvatar(
                radius: 10,
                backgroundColor: Colors.white,
                child: Icon(icon, size: 12, color: Colors.grey[800]),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  Widget _addHighlightButton() {
    return Column(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.grey[100],
          ),
          child: const Icon(Icons.add, color: Colors.grey),
        ),
        const SizedBox(height: 6),
        const Text("New", style: TextStyle(fontSize: 12)),
      ],
    );
  }
}
