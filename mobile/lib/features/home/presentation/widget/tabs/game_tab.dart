import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class GameTab extends StatefulWidget {
  const GameTab({super.key});

  @override
  State<GameTab> createState() => _GameTabState();
}

class _GameTabState extends State<GameTab> {
  static const Color _primaryColor = Color.fromARGB(255, 4, 130, 213);
  static const Color _purple = Color(0xFF6C5CE7);

  final int _bannerIndex = 0;

  // data Stats
  final List<Map<String, dynamic>> _stats = [
    {
      'animation': 'assets/animations/games.json',
      'fallbackEmoji': '🎮',
      'value': '35K+',
      'label': 'Games',
    },
    {
      'animation': 'assets/animations/community.json',
      'fallbackEmoji': '👥',
      'value': '18M+',
      'label': 'Players',
    },
    {
      'animation': 'assets/animations/genre.json',
      'fallbackEmoji': '🎯',
      'value': '150+',
      'label': 'Genres',
      'scale': 1.8,
    },
    {
      'animation': 'assets/animations/time.json',
      'fallbackEmoji': '🕒',
      'value': '420',
      'label': 'Online Now',
    },
  ];

  // ទិន្នន័យ Continue Playing (មាន progress bar)
  final List<Map<String, dynamic>> _continuePlaying = [
    {
      'title': 'Clash Kingdoms',
      'image': 'assets/images/game6.png',
      'gradient': [const Color(0xFF2E7D9A), const Color(0xFF1B4965)],
      'icon': Icons.castle_rounded,
      'progress': 0.7,
    },
    {
      'title': 'Island Adventure',
      'image': 'assets/images/game10.png',
      'gradient': [const Color(0xFFE8973A), const Color(0xFFB5651D)],
      'icon': Icons.terrain_rounded,
      'progress': 0.45,
    },
    {
      'title': 'Space Frontiers',
      'image': 'assets/images/game11.png',
      'gradient': [const Color(0xFF3AB0E8), const Color(0xFF1B6FA8)],
      'icon': Icons.rocket_launch_rounded,
      'progress': 0.9,
    },
    {
      'title': 'Zombie Survival',
      'image': 'assets/images/game12.png',
      'gradient': [const Color(0xFFE85E9A), const Color(0xFF9A3A6E)],
      'icon': Icons.sports_esports_rounded,
      'progress': 0.3,
    },
  ];

  // ទិន្នន័យ Trending Games
  final List<Map<String, dynamic>> _trendingGames = [
    {
      'title': 'Call of Arena',
      'image': 'assets/images/game7.png',
      'category': 'Action • RPG',
      'gradient': [const Color(0xFF1E3C72), const Color(0xFF2A5298)],
      'icon': Icons.gps_fixed_rounded,
      'rating': 4.8,
      'players': '2.4M',
    },
    {
      'title': 'Gods of Olympus',
      'image': 'assets/images/game8.png',
      'category': 'RPG • Strategy',
      'gradient': [const Color(0xFFF2994A), const Color(0xFFF2C94C)],
      'icon': Icons.auto_awesome_rounded,
      'rating': 4.7,
      'players': '1.8M',
    },
    {
      'title': 'CarX Street',
      'image': 'assets/images/game9.png',
      'category': 'Racing • Sport',
      'gradient': [const Color(0xFF00CFFF), const Color(0xFF6C5CE7)],
      'icon': Icons.directions_car_filled_rounded,
      'rating': 4.6,
      'players': '3.1M',
    },
    {
      'title': 'Block Puzzle',
      'image': 'assets/images/game6.png',
      'category': 'Puzzle • Casual',
      'gradient': [const Color(0xFF11998E), const Color(0xFF38EF7D)],
      'icon': Icons.grid_view_rounded,
      'rating': 4.9,
      'players': '1.2M',
    },
    {
      'title': 'Fishing Master',
      'image': 'assets/images/game13.png',
      'category': 'Sports • Simulation',
      'gradient': [const Color(0xFF2C5364), const Color(0xFF0F2027)],
      'icon': Icons.set_meal_rounded,
      'rating': 4.7,
      'players': '952K',
    },
  ];

  // ទិន្នន័យ New Releases
  final List<Map<String, dynamic>> _newReleases = [
    {
      'title': 'Cyber Nexus',
      'image': 'assets/images/game14.png',
      'category': 'Action • Sci-Fi',
      'gradient': [const Color(0xFF485563), const Color(0xFF29323C)],
      'icon': Icons.local_shipping_rounded,
      'rating': 4.6,
      'players': '312K',
    },
    {
      'title': 'Magic Academy',
      'image': 'assets/images/game15.png',
      'category': 'RPG • Adventure',
      'gradient': [const Color(0xFF6C5CE7), const Color(0xFFA29BFE)],
      'icon': Icons.auto_stories_rounded,
      'rating': 4.8,
      'players': '540K',
    },
    {
      'title': 'Merge Planet',
      'image': 'assets/images/game16.png',
      'category': 'Puzzle • Casual',
      'gradient': [const Color(0xFF0F2027), const Color(0xFF2C5364)],
      'icon': Icons.public_rounded,
      'rating': 4.7,
      'players': '198K',
    },
    {
      'title': 'Ninja Legends',
      'image': 'assets/images/game17.png',
      'category': 'Action • Fighting',
      'gradient': [const Color(0xFFB79554), const Color(0xFF6E4F1F)],
      'icon': Icons.sports_martial_arts_rounded,
      'rating': 4.6,
      'players': '267K',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      // GameTab is rendered inside CourseTab, which already supplies 16px of
      // horizontal page padding.  Adding it again here made every game card
      // sit 32px away from each side on a phone.
      padding: const EdgeInsets.only(top: 4, bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeroBanner(),
          const SizedBox(height: 20),
          _buildStatsBar(),
          const SizedBox(height: 24),
          _buildSectionHeader('Continue Playing'),
          const SizedBox(height: 12),
          _buildContinuePlaying(),
          const SizedBox(height: 24),
          _buildSectionHeader('🔥 Trending Games'),
          const SizedBox(height: 12),
          _buildTrendingList(),
          const SizedBox(height: 24),
          _buildSectionHeader('✨ New Releases'),
          const SizedBox(height: 12),
          _buildNewReleasesList(),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // Hero Banner ("Shadow Legends" style)
  Widget _buildHeroBanner() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          height: 180,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [_purple, _primaryColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: _gameImage(
                  'assets/images/game1.png',
                  fallbackGradient: [_purple, _primaryColor],
                  fallbackIcon: Icons.sports_esports_rounded,
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: LinearGradient(
                      colors: [
                        Colors.black.withValues(alpha: 0.38),
                        Colors.black.withValues(alpha: 0.04),
                      ],
                      begin: Alignment.bottomLeft,
                      end: Alignment.topRight,
                    ),
                  ),
                ),
              ),
              Positioned(
                right: -10,
                top: -10,
                child: Icon(
                  Icons.sports_esports_rounded,
                  size: 130,
                  color: Colors.white.withValues(alpha: 0.12),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    const Text(
                      'Shadow Legends',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Epic battles. Legendary heroes.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.play_arrow_rounded,
                                color: _purple,
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Play Now',
                                style: TextStyle(
                                  color: _purple,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.favorite_border_rounded,
                                color: Colors.white,
                                size: 14,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Favorites',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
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

  // Stats bar (4 columns)
  Widget _buildStatsBar() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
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
      child: Row(
        children: _stats.map((s) {
          return Expanded(
            child: Column(
              children: [
                SizedBox(
                  height: 26,
                  width: 26,
                  child: Transform.scale(
                    scale: (s['scale'] as double?) ?? 1.0,
                    child: _statIcon(s['animation'], s['fallbackEmoji']),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  s['value'],
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                Text(
                  s['label'],
                  style: TextStyle(fontSize: 9, color: Colors.grey.shade600),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }).toList(),
      ),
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

  // Continue Playing — horizontal scroll cards with progress bar
  Widget _buildContinuePlaying() {
    return SizedBox(
      height: 140,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _continuePlaying.length,
        separatorBuilder: (context, i) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final game = _continuePlaying[i];
          return Container(
            width: 130,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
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
              children: [
                SizedBox(
                  height: 75,
                  width: double.infinity,
                  child: _gameImage(
                    game['image'],
                    fallbackGradient: game['gradient'],
                    fallbackIcon: game['icon'],
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        game['title'],
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: game['progress'],
                          minHeight: 4,
                          backgroundColor: Colors.grey.shade200,
                          valueColor: AlwaysStoppedAnimation(_primaryColor),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // Trending Games — horizontal scroll cards
  Widget _buildTrendingList() {
    return SizedBox(
      height: 190,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _trendingGames.length,
        separatorBuilder: (context, i) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final game = _trendingGames[i];
          return Container(
            width: 150,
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
                    SizedBox(
                      height: 105,
                      width: double.infinity,
                      child: _gameImage(
                        game['image'],
                        fallbackGradient: game['gradient'],
                        fallbackIcon: game['icon'],
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(16),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: _primaryColor,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'TRENDING',
                          style: TextStyle(
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 8,
                      bottom: 8,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.9),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.15),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.play_arrow_rounded,
                          color: _primaryColor,
                          size: 16,
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        game['title'],
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        game['category'],
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey.shade600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 12),
                          const SizedBox(width: 2),
                          Text(
                            '${game['rating']}',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.person,
                            size: 11,
                            color: Colors.grey.shade500,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            game['players'],
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // Same card size and horizontal scrolling behaviour as Trending Games.
  Widget _buildNewReleasesList() {
    return SizedBox(
      height: 190,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _newReleases.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final game = _newReleases[i];
          return Container(
            width: 150,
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
                    SizedBox(
                      height: 105,
                      width: double.infinity,
                      child: _gameImage(
                        game['image'],
                        fallbackGradient: game['gradient'],
                        fallbackIcon: game['icon'],
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(16),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: _primaryColor,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'NEW',
                          style: TextStyle(
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 8,
                      bottom: 8,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.9),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.15),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.play_arrow_rounded,
                          color: _primaryColor,
                          size: 16,
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        game['title'],
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        game['category'],
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey.shade600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 12),
                          const SizedBox(width: 2),
                          Text(
                            '${game['rating']}',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.person,
                            size: 11,
                            color: Colors.grey.shade500,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            game['players'],
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _statIcon(String animationPath, String fallbackEmoji) {
    return Lottie.asset(
      animationPath,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) {
        return Center(
          child: Text(fallbackEmoji, style: const TextStyle(fontSize: 18)),
        );
      },
    );
  }

  Widget _gameImage(
    String imagePath, {
    required List<Color> fallbackGradient,
    required IconData fallbackIcon,
    required BorderRadius borderRadius,
  }) {
    Widget fallback() => Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: fallbackGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      alignment: Alignment.center,
      child: Icon(
        fallbackIcon,
        color: Colors.white.withValues(alpha: 0.9),
        size: 34,
      ),
    );

    return ClipRRect(
      borderRadius: borderRadius,
      child: Image.asset(
        imagePath,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, _, _) => fallback(),
      ),
    );
  }
}
