import 'dart:async' hide unawaited;
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:elearning_social_mobile/features/home/data/models/song_model.dart';
import 'package:elearning_social_mobile/features/home/data/services/song_service.dart';

class _MockPlaylist {
  final String title;
  final String meta;
  final Color color;
  final String imageUrl;

  const _MockPlaylist({
    required this.title,
    required this.meta,
    required this.color,
    required this.imageUrl,
  });
}

class _MockArtist {
  final String name;
  final String listeners;
  final Color color;
  final String imageUrl;

  const _MockArtist({
    required this.name,
    required this.listeners,
    required this.color,
    required this.imageUrl,
  });
}

const _kPlaylists = <_MockPlaylist>[
  _MockPlaylist(
    title: 'បទចាស់',
    meta: '50 Songs',
    color: Color(0xFFE76F51),
    imageUrl: 'https://picsum.photos/id/1043/300/300',
  ),
  _MockPlaylist(
    title: 'បទស្រទន់',
    meta: '35 Songs',
    color: Color(0xFF457B9D),
    imageUrl: 'https://picsum.photos/id/1050/300/300',
  ),
  _MockPlaylist(
    title: 'បទសម័យ',
    meta: '40 Songs',
    color: Color(0xFF6A4C93),
    imageUrl: 'https://picsum.photos/id/1059/300/300',
  ),
  _MockPlaylist(
    title: 'បទ Remix',
    meta: '40 Songs',
    color: Color(0xFF386641),
    imageUrl: 'https://picsum.photos/id/1060/300/300',
  ),
];

const _kGenres = ['ចម្រៀងចាស់', 'បទចម្រុះ', 'Pop', 'Hip Hop', 'បទកំសាន្ត'];

const _kArtists = <_MockArtist>[
  _MockArtist(
    name: 'Preap Sovath',
    listeners: '12.5M',
    color: Color(0xFFEF476F),
    imageUrl: 'assets/images/art2.png',
  ),
  _MockArtist(
    name: 'Tep Piseth',
    listeners: '10.2M',
    color: Color(0xFF264653),
    imageUrl: 'assets/images/art1.png',
  ),
  _MockArtist(
    name: 'Sinn Sisamouth',
    listeners: '8.7M',
    color: Color(0xFFF4A261),
    imageUrl: 'assets/images/art3.png',
  ),
  _MockArtist(
    name: 'Aok sokunkanha',
    listeners: '7.1M',
    color: Color(0xFF2A9D8F),
    imageUrl: 'assets/images/art4.png',
  ),
  _MockArtist(
    name: 'Mann Vanda',
    listeners: '0M',
    color: Color(0xFF9C27B0),
    imageUrl: 'assets/images/art5.png',
  ),
  _MockArtist(
    name: 'Ny Rathana',
    listeners: '0M',
    color: Color(0xFF00838F),
    imageUrl: 'assets/images/art6.png',
  ),
  _MockArtist(
    name: 'Meas Soksophea',
    listeners: '0M',
    color: Color(0xFFD84315),
    imageUrl: 'assets/images/art7.png',
  ),
  _MockArtist(
    name: 'G-Deveth',
    listeners: '0M',
    color: Color(0xFF5D4037),
    imageUrl: 'assets/images/art8.png',
  ),
];

/// MusicTab
class MusicTab extends StatefulWidget {
  const MusicTab({super.key});

  @override
  State<MusicTab> createState() => _MusicTabState();
}

class _MusicTabState extends State<MusicTab>
    with SingleTickerProviderStateMixin {
  static const _primaryBlue = Color(0xFF3860F8);
  static const _tabTitles = ['Discover', 'My Music', 'Artists', 'Albums'];

  late final TabController _tabController;
  final SongService _songService = SongService();
  final AudioPlayer _audioPlayer = AudioPlayer();
  final ScrollController _artistScrollController = ScrollController();
  Timer? _artistAutoScrollTimer;
  bool _artistScrollForward = true;

  Song? _nowPlaying;
  bool _isPlaying = false;

  bool _loading = true;
  String? _error;

  List<Song> _continueListening = [];
  List<Song> _topSongs = [];
  List<Song> _likedSongs = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabTitles.length, vsync: this);
    _audioPlayer.playerStateStream.listen((state) {
      if (!mounted) return;
      setState(() => _isPlaying = state.playing);
    });
    _startArtistAutoScroll();
    _loadData();
  }

  void _startArtistAutoScroll() {
    _artistAutoScrollTimer = Timer.periodic(const Duration(milliseconds: 30), (timer) {
      if (!_artistScrollController.hasClients) return;
      final maxScroll = _artistScrollController.position.maxScrollExtent;
      final current = _artistScrollController.position.pixels;
      double next = current + (_artistScrollForward ? 0.8 : -0.8);
      if (next >= maxScroll) {
        next = maxScroll;
        _artistScrollForward = false;
      } else if (next <= 0) {
        next = 0;
        _artistScrollForward = true;
      }
      _artistScrollController.jumpTo(next);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _audioPlayer.dispose();
    _artistAutoScrollTimer?.cancel();
    _artistScrollController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        _songService.fetchContinueListening(limit: 10),
        _songService.fetchTopSongs(limit: 10),
        _songService.fetchLikedSongs(limit: 50),
      ]);
      if (!mounted) return;
      setState(() {
        _continueListening = results[0];
        _topSongs = results[1];
        _likedSongs = results[2];
        _loading = false;
      });
    } catch (e) {
      debugPrint('MusicTab _loadData error: $e');
      if (!mounted) return;
      setState(() {
        _error = 'ការទាញយកទិន្នន័យបានបរាជ័យ សូមព្យាយាមម្តងទៀត';
        _loading = false;
      });
    }
  }

  Future<void> _playSong(Song song) async {
    setState(() => _nowPlaying = song);
    try {
      await _audioPlayer.setUrl(song.fullAudioUrl);
      await _audioPlayer.play();

      unawaited(_songService.incrementPlayCount(song.id));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('មិនអាចចាក់បទចម្រៀងនេះបានទេ')),
      );
    }
  }

  void _togglePlayPause() {
    if (_isPlaying) {
      _audioPlayer.pause();
    } else {
      _audioPlayer.play();
    }
  }

  Future<void> _toggleLike(Song song) async {
    final newLiked = !song.liked;
    final updated = song.copyWith(
      liked: newLiked,
      likeCount: song.likeCount + (newLiked ? 1 : -1),
    );

    // Optimistic update across every list that might contain this song.
    setState(() {
      _continueListening = _replaceSong(_continueListening, updated);
      _topSongs = _replaceSong(_topSongs, updated);
      if (newLiked) {
        if (!_likedSongs.any((s) => s.id == song.id)) {
          _likedSongs = [updated, ..._likedSongs];
        } else {
          _likedSongs = _replaceSong(_likedSongs, updated);
        }
      } else {
        _likedSongs = _likedSongs.where((s) => s.id != song.id).toList();
      }
      if (_nowPlaying?.id == song.id) _nowPlaying = updated;
    });

    try {
      if (newLiked) {
        await _songService.likeSong(song.id);
      } else {
        await _songService.unlikeSong(song.id);
      }
    } catch (_) {
      // revert on failure
      if (!mounted) return;
      setState(() {
        _continueListening = _replaceSong(_continueListening, song);
        _topSongs = _replaceSong(_topSongs, song);
        _likedSongs = newLiked
            ? _likedSongs.where((s) => s.id != song.id).toList()
            : [song, ..._likedSongs];
        if (_nowPlaying?.id == song.id) _nowPlaying = song;
      });
    }
  }

  List<Song> _replaceSong(List<Song> list, Song updated) {
    return list.map((s) => s.id == updated.id ? updated : s).toList();
  }

  void _openHistory() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _buildHistorySheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                _buildTopBar(),
                _buildTabBar(),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildDiscoverTab(),
                      _buildMyMusicTab(),
                      _buildArtistsTab(),
                      _buildAlbumsTab(),
                    ],
                  ),
                ),
              ],
            ),
            if (_nowPlaying != null)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: _buildMiniPlayer(),
              ),
          ],
        ),
      ),
    );
  }

  // Top bar: search + history + notifications
  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () {},
              borderRadius: BorderRadius.circular(12),
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(Icons.search, color: Colors.grey.shade500, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Search songs, artists...',
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          _topBarIconButton(icon: Icons.history, onTap: _openHistory),
          const SizedBox(width: 8),
          _topBarIconButton(icon: Icons.notifications_none, onTap: () {}),
        ],
      ),
    );
  }

  Widget _topBarIconButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 44,
        width: 44,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, size: 20),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        labelColor: _primaryBlue,
        unselectedLabelColor: Colors.grey.shade600,
        indicatorColor: _primaryBlue,
        indicatorSize: TabBarIndicatorSize.label,
        labelStyle: const TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
        ),
        tabAlignment: TabAlignment.start,
        tabs: _tabTitles.map((t) => Tab(text: t)).toList(),
      ),
    );
  }

  // Tab 1: Discover
  Widget _buildDiscoverTab() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!, style: TextStyle(color: Colors.grey.shade600)),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loadData,
              child: const Text('ព្យាយាមម្តងទៀត'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildFeaturedBanner()),
          SliverToBoxAdapter(
            child: _buildHorizontalSongSection(
              title: 'Continue Listening',
              songs: _continueListening,
            ),
          ),
          SliverToBoxAdapter(
            child: _buildHorizontalSongSection(
              title: 'Top Song',
              songs: _topSongs,
              showHeart: true,
            ),
          ),
          SliverToBoxAdapter(child: _buildPlaylistSection()),
          SliverToBoxAdapter(child: _buildGenreSection()),
          SliverToBoxAdapter(child: _buildSectionHeader('Trending Songs')),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) =>
                  _buildTrendingRow(_topSongs[index], rank: index + 1),
              childCount: _topSongs.length,
            ),
          ),
          SliverToBoxAdapter(child: _buildArtistSection()),
          SliverToBoxAdapter(
            child: SizedBox(height: _bottomInset(context)),
          ),
        ],
      ),
    );
  }

  // Tab 2: My Music (liked songs)
  Widget _buildMyMusicTab() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_likedSongs.isEmpty) {
      return _buildEmptyState(
        icon: Icons.favorite_border,
        text: 'អ្នកមិនទាន់ចូលចិត្តចម្រៀងណាមួយនៅឡើយទេ',
      );
    }
    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: EdgeInsets.fromLTRB(0, 8, 0, _bottomInset(context)),
        itemCount: _likedSongs.length,
        itemBuilder: (context, index) =>
            _buildTrendingRow(_likedSongs[index], showRank: false),
      ),
    );
  }

  // Tab 3: Artists (still mock — no endpoint yet)
  Widget _buildArtistsTab() {
    return GridView.builder(
      padding: EdgeInsets.fromLTRB(16, 16, 16, _bottomInset(context)),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 14,
        childAspectRatio: 0.78,
      ),
      itemCount: _kArtists.length,
      itemBuilder: (context, index) {
        final artist = _kArtists[index];
        return _buildArtistCard(artist, rank: index < 3 ? index + 1 : null);
      },
    );
  }

  // Artist card — image with gradient overlay, rank badge, play button
  Widget _buildArtistCard(_MockArtist artist, {int? rank}) {
    return GestureDetector(
      onTap: () {},
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _artistCardImage(artist.imageUrl, artist.name, artist.color),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.10),
                      Colors.black.withValues(alpha: 0.78),
                    ],
                    stops: const [0.0, 0.55, 1.0],
                  ),
                ),
              ),
            ),
            if (rank != null)
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _primaryBlue,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  child: Text(
                    '#$rank',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                height: 30,
                width: 30,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.9),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.play_arrow,
                  size: 17,
                  color: Colors.black87,
                ),
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    artist.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(
                        Icons.headphones,
                        size: 11,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${artist.listeners} listeners',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 10.5,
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
    );
  }

  Widget _artistCardImage(String imageUrl, String name, Color color) {
    Widget fallback() => Container(
      color: color,
      alignment: Alignment.center,
      child: Text(
        name.isNotEmpty ? String.fromCharCode(name.runes.first) : '?',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 40,
          fontWeight: FontWeight.bold,
        ),
      ),
    );

    if (imageUrl.isEmpty) return fallback();
    final isNetwork = imageUrl.startsWith('http');
    return isNetwork
        ? Image.network(
            imageUrl,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => fallback(),
          )
        : Image.asset(
            imageUrl,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => fallback(),
          );
  }

  // Tab 4: Albums (still mock — no endpoint yet)
  Widget _buildAlbumsTab() {
    return GridView.builder(
      padding: EdgeInsets.fromLTRB(16, 16, 16, _nowPlaying != null ? 90 : 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 0.78,
      ),
      itemCount: _kPlaylists.length,
      itemBuilder: (context, index) {
        final pl = _kPlaylists[index];
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: _albumArt(
                pl.color,
                pl.title,
                size: double.infinity,
                imageUrl: pl.imageUrl,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              pl.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),
            Text(
              pl.meta,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey.shade600,
                height: 1.4,
              ),
            ),
          ],
        );
      },
    );
  }

  // History bottom sheet — reuses Continue Listening as recent history
  Widget _buildHistorySheet() {
    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            Container(
              margin: const EdgeInsets.symmetric(vertical: 10),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'History',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Expanded(
              child: _continueListening.isEmpty
                  ? Center(
                      child: Text(
                        'គ្មានប្រវត្តិស្តាប់ទេ',
                        style: TextStyle(color: Colors.grey.shade500),
                      ),
                    )
                  : ListView.builder(
                      controller: scrollController,
                      padding: const EdgeInsets.only(bottom: 16),
                      itemCount: _continueListening.length,
                      itemBuilder: (context, index) => _buildTrendingRow(
                        _continueListening[index],
                        showRank: false,
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }

  // Featured banner
  Widget _buildFeaturedBanner() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Container(
          constraints: const BoxConstraints(minHeight: 190),
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF232526), Color(0xFF3860F8)],
            ),
          ),
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                'FEATURED PLAYLIST',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Discover Weekly',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'ចម្រៀងថ្មីៗល្អបំផុត ជ្រើសរើសសម្រាប់អ្នក',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 12,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: _topSongs.isEmpty
                        ? null
                        : () => _playSong(_topSongs.first),
                    icon: const Icon(Icons.play_arrow, size: 18),
                    label: const Text('Play Now'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(
                      Icons.favorite_border,
                      size: 16,
                      color: Colors.white,
                    ),
                    label: const Text(
                      'Save',
                      style: TextStyle(color: Colors.white, fontSize: 13),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.white54),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Horizontal song section (Continue Listening / Top Song)
  Widget _buildHorizontalSongSection({
    required String title,
    required List<Song> songs,
    bool showHeart = false,
  }) {
    if (songs.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(title),
        SizedBox(
          height: 190,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: songs.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final song = songs[index];
              return GestureDetector(
                onTap: () => _playSong(song),
                child: SizedBox(
                  width: 130,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        children: [
                          _albumArt(
                            song.fallbackColor,
                            song.title,
                            size: 130,
                            imageUrl: song.fullCoverUrl,
                          ),
                          if (showHeart)
                            Positioned(
                              top: 6,
                              right: 6,
                              child: GestureDetector(
                                onTap: () => _toggleLike(song),
                                child: Icon(
                                  song.liked
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  size: 16,
                                  color: song.liked
                                      ? Colors.redAccent
                                      : Colors.white,
                                ),
                              ),
                            ),
                          Positioned(bottom: 6, right: 6, child: _playCircle()),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        song.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                        ),
                      ),
                      Text(
                        song.artist,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade600,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // Playlists (still mock)
  Widget _buildPlaylistSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('Top Playlists'),
        SizedBox(
          height: 172,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _kPlaylists.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final pl = _kPlaylists[index];
              return SizedBox(
                width: 120,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _albumArt(
                      pl.color,
                      pl.title,
                      size: 110,
                      imageUrl: pl.imageUrl,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      pl.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                      ),
                    ),
                    Text(
                      pl.meta,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // Genres (still mock)
  Widget _buildGenreSection() {
    const colors = [
      Color(0xFF3860F8),
      Color(0xFFEF476F),
      Color(0xFFF4A261),
      Color(0xFF7B2CBF),
      Color(0xFF2A9D8F),
      Color(0xFF386641),
      Color(0xFF6A4C93),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('Genres'),
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _kGenres.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              return Chip(
                label: Text(
                  _kGenres[index],
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                backgroundColor: colors[index % colors.length],
                padding: const EdgeInsets.symmetric(horizontal: 6),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              );
            },
          ),
        ),
        const SizedBox(height: 4),
      ],
    );
  }

  // Trending / generic song row (also used for My Music + History)
  Widget _buildTrendingRow(Song song, {bool showRank = true, int? rank}) {
    return InkWell(
      onTap: () => _playSong(song),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            if (showRank)
              SizedBox(
                width: 22,
                child: Text(
                  '${rank ?? ''}',
                  style: TextStyle(
                    color: Colors.grey.shade500,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            _albumArt(
              song.fallbackColor,
              song.title,
              size: 42,
              radius: 8,
              imageUrl: song.fullCoverUrl,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    song.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    song.artist,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              song.durationText,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => _toggleLike(song),
              child: Icon(
                song.liked ? Icons.favorite : Icons.favorite_border,
                size: 18,
                color: song.liked ? Colors.redAccent : Colors.grey.shade400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Artists (Discover tab horizontal section — still mock)
  Widget _buildArtistSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('Top Artists'),
        SizedBox(
          height: 112,
          child: ListView.separated(
            controller: _artistScrollController,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _kArtists.length,
            separatorBuilder: (_, _) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              final artist = _kArtists[index];
              return SizedBox(
                width: 74,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _circleImage(
                      artist.imageUrl,
                      artist.name,
                      artist.color,
                      size: 56,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      artist.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // Mini player
  Widget _buildMiniPlayer() {
    final song = _nowPlaying!;
    return Container(
      height: 68,
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          _albumArt(
            song.fallbackColor,
            song.title,
            size: 46,
            radius: 10,
            imageUrl: song.fullCoverUrl,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  song.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  song.artist,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          IconButton(icon: const Icon(Icons.skip_previous), onPressed: () {}),
          Container(
            decoration: const BoxDecoration(
              color: _primaryBlue,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: Icon(
                _isPlaying ? Icons.pause : Icons.play_arrow,
                color: Colors.white,
                size: 20,
              ),
              onPressed: _togglePlayPause,
            ),
          ),
          IconButton(icon: const Icon(Icons.skip_next), onPressed: () {}),
          const SizedBox(width: 4),
          IconButton(
            icon: const Icon(Icons.close, size: 18, color: Colors.grey),
            onPressed: () {
              _audioPlayer.stop();
              setState(() => _nowPlaying = null);
            },
          ),
        ],
      ),
    );
  }

  // Empty state
  Widget _buildEmptyState({required IconData icon, required String text}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade600,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

   double _bottomInset(BuildContext context) {
    final safeBottom = MediaQuery.of(context).padding.bottom;
    final miniPlayerHeight = _nowPlaying != null ? 76.0 : 0.0;
    return safeBottom + miniPlayerHeight + 24;
  }

  // Shared helpers
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold),
          ),
          Text(
            'View all',
            style: TextStyle(
              fontSize: 12.5,
              color: _primaryBlue,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _albumArt(
    Color color,
    String title, {
    required double size,
    double radius = 14,
    String? imageUrl,
  }) {
    Widget fallback() => Container(
      height: size == double.infinity ? null : size,
      width: size == double.infinity ? null : size,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
      alignment: Alignment.center,
      child: Text(
        title.isNotEmpty ? String.fromCharCode(title.runes.first) : '?',
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.9),
          fontSize: size == double.infinity ? 28 : size * 0.32,
          fontWeight: FontWeight.bold,
        ),
      ),
    );

    if (imageUrl == null || imageUrl.isEmpty) return fallback();

    final isNetwork = imageUrl.startsWith('http');

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: isNetwork
          ? Image.network(
              imageUrl,
              height: size == double.infinity ? null : size,
              width: size == double.infinity ? null : size,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return Container(
                  height: size == double.infinity ? null : size,
                  width: size == double.infinity ? null : size,
                  color: color.withValues(alpha: 0.25),
                  alignment: Alignment.center,
                  child: const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                );
              },
              errorBuilder: (context, error, stackTrace) => fallback(),
            )
          : Image.asset(
              imageUrl,
              height: size == double.infinity ? null : size,
              width: size == double.infinity ? null : size,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => fallback(),
            ),
    );
  }

  Widget _circleImage(
    String imageUrl,
    String name,
    Color color, {
    required double size,
  }) {
    Widget fallback() => Container(
      height: size,
      width: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Text(
        name.isNotEmpty ? String.fromCharCode(name.runes.first) : '?',
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 0.34,
          fontWeight: FontWeight.bold,
        ),
      ),
    );

    if (imageUrl.isEmpty) return fallback();

    final isNetwork = imageUrl.startsWith('http');

    return ClipOval(
      child: isNetwork
          ? Image.network(
              imageUrl,
              height: size,
              width: size,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return SizedBox(
                  height: size,
                  width: size,
                  child: const Center(
                    child: SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                );
              },
              errorBuilder: (context, error, stackTrace) => fallback(),
            )
          : Image.asset(
              imageUrl,
              height: size,
              width: size,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => fallback(),
            ),
    );
  }

  Widget _playCircle() {
    return Container(
      height: 26,
      width: 26,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 4),
        ],
      ),
      child: const Icon(Icons.play_arrow, size: 16, color: Colors.black87),
    );
  }
}

// small helper so `unawaited(...)` reads cleanly without importing dart:async
// ignore: unreachable_from_main
void unawaited(Future<void> future) {}
