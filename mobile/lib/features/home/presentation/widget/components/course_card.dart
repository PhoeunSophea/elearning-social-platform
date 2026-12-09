import 'package:flutter/material.dart';

class CourseCard extends StatelessWidget {
  final VoidCallback onDelete;

  const CourseCard({super.key, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      // Compact spacing to save vertical screen space
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 195, 220, 251), // Light pastel green
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        children: [
          Row(
            children: [
              // 1. Image section using local Asset
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.asset(
                  'assets/images/chea.png', // Path to your local image asset
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.image_outlined, color: Colors.black26),
                ),
              ),
              const SizedBox(width: 12),

              // 2. Text and Price details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Creative UI/UX Design',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2C3E50),
                      ),
                    ),
                    const SizedBox(height: 6),

                    // Price Tags Row
                    Row(
                      children: [
                        _buildPrice('\$'),
                        const SizedBox(width: 4),
                        _buildPrice('20', isBold: true),
                        const SizedBox(width: 4),
                        _buildPrice('50', isLineThrough: true),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          // 3. Delete/Close Button (Top-Right)
          Positioned(
            top: 2,
            right: 2,
            child: GestureDetector(
              onTap: onDelete,
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, size: 13, color: Colors.grey),
              ),
            ),
          ),

          // 4. Duration Badge (Bottom-Right)
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                '1h 30min',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  color: Colors.redAccent,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper widget to build consistent price tags
  Widget _buildPrice(
    String text, {
    bool isLineThrough = false,
    bool isBold = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          color: isLineThrough ? Colors.red.shade400 : Colors.black,
          decoration: isLineThrough
              ? TextDecoration.lineThrough
              : TextDecoration.none,
        ),
      ),
    );
  }
}
