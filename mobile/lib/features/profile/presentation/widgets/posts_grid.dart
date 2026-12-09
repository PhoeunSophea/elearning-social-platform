import 'package:flutter/material.dart';

class PostsGrid extends StatefulWidget {
  const PostsGrid({super.key});

  @override
  State<PostsGrid> createState() => _PostsGridState();
}

class _PostsGridState extends State<PostsGrid>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      // បន្ថែម Container នេះដើម្បីបង្កើត margin ឱ្យស្មើនឹង card ខាងលើ
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        children: [
          TabBar(
            controller: _tabController,
            labelColor: Colors.black,
            unselectedLabelColor: Colors.grey,
            indicatorColor: Colors.black,
            indicatorWeight: 2,

            labelStyle: const TextStyle(fontWeight: FontWeight.bold),
            tabs: const [
              Tab(icon: Icon(Icons.grid_view_rounded), text: "Posts"),
              Tab(icon: Icon(Icons.photo_library_outlined), text: "Photos"),
              Tab(icon: Icon(Icons.play_circle_outline), text: "Videos"),
              Tab(icon: Icon(Icons.person_outline), text: "Tagged"),
            ],
          ),

          SizedBox(
            height: 400,
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildGridView(),
                const Center(child: Text("Photos Tab")),
                const Center(child: Text("Videos Tab")),
                const Center(child: Text("Tagged Tab")),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGridView() {
    // ដាក់ឈ្មោះរូបភាពឱ្យត្រូវតាម folder assets/images/ របស់បង
    final List<String> postImages = [
      'assets/images/bath.png',
      'assets/images/klin.png',
      'assets/images/lyheng.png',
      'assets/images/rachit.png',
      'assets/images/visal.png',
      'assets/images/learn.png',
    ];

    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 4,
        mainAxisSpacing: 4,
      ),
      itemCount: postImages.length,
      itemBuilder: (context, index) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: Image.asset(
            postImages[index],
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              color: Colors.grey[200],
              child: const Icon(Icons.image_not_supported),
            ),
          ),
        );
      },
    );
  }
}
