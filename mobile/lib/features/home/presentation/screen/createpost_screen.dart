import 'package:provider/provider.dart';
import 'package:elearning_social_mobile/features/auth/presentation/providers/profile_provider.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:elearning_social_mobile/features/home/data/services/post_service.dart';
import 'package:elearning_social_mobile/core/utils/image_url.dart';
import 'package:video_player/video_player.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  bool isPostEnabled = false;
  final TextEditingController _controller = TextEditingController();

  final PostService _postService = PostService();
  bool _isUploading = false;
  
  final List<File> _selectedImages = [];
  File? _selectedVideo; 
  VideoPlayerController? _videoController;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickMultipleImages() async {
    final List<XFile> pickedFiles = await _picker.pickMultiImage();
    if (pickedFiles.isNotEmpty) {
      setState(() {
        _selectedImages.addAll(pickedFiles.map((e) => File(e.path)).toList());
        isPostEnabled = true;
      });
    }
  }

  //viedo upload
  Future<void> _pickVideo() async {
  final XFile? pickedFile = await _picker.pickVideo(source: ImageSource.gallery);
  if (pickedFile != null) {

    _videoController?.dispose();

    final controller = VideoPlayerController.file(File(pickedFile.path));
    await controller.initialize();

    setState(() {
      _selectedVideo = File(pickedFile.path);
      _videoController = controller;
      isPostEnabled = true;
    });
  }
}

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      setState(() {
        isPostEnabled = _controller.text.isNotEmpty ||
          _selectedImages.isNotEmpty ||
          _selectedVideo != null;          
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _videoController?.dispose();
    super.dispose();
  }

  // Widget 
  Widget _buildImageGrid() {
    int count = _selectedImages.length;
    if (count == 0) return const SizedBox.shrink();

    if (count == 1) {
      return Container(
        height: 250,
        margin: const EdgeInsets.all(16),
        // បន្ថែម ClipRRect នៅទីនេះ!
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15), 
          child: Image.file(_selectedImages[0], fit: BoxFit.cover),
        ),
      );
    }

    // image 2
    if (count == 2) {
      return Container(
        height: 200,
        margin: const EdgeInsets.all(16), 
        child: Row(
          children: [
            // បន្ថែម ClipRRect ឱ្យរូបទាំង ២!
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: AspectRatio(aspectRatio: 1, child: Image.file(_selectedImages[0], fit: BoxFit.cover)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: AspectRatio(aspectRatio: 1, child: Image.file(_selectedImages[1], fit: BoxFit.cover)),
              ),
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: 
          const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 1.5
          ),
        itemCount: count,
        itemBuilder: (context, index) => ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.file(
            _selectedImages[index], 
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }

Widget _buildVideoPreview() {
  if (_selectedVideo == null || _videoController == null || !_videoController!.value.isInitialized) {
    return const SizedBox.shrink();
  }

  return Container(
    height: 300,
    width: double.infinity,
    margin: const EdgeInsets.all(16),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(15),
      child: Container(
        color: Colors.black,                        // ➕ background ខ្មៅពេញ container
        child: Stack(
          alignment: Alignment.center,
          fit: StackFit.expand,
          children: [
            FittedBox(
              fit: BoxFit.contain,                    // ➕ ប្តូរពី cover → contain
              child: SizedBox(
                width: _videoController!.value.size.width,
                height: _videoController!.value.size.height,
                child: VideoPlayer(_videoController!),
              ),
            ),
            GestureDetector(
              onTap: () {
                setState(() {
                  _videoController!.value.isPlaying
                      ? _videoController!.pause()
                      : _videoController!.play();
                });
              },
              child: AnimatedOpacity(
                opacity: _videoController!.value.isPlaying ? 0.0 : 1.0,
                duration: const Duration(milliseconds: 200),
                child: const Icon(
                  Icons.play_circle_fill,
                  color: Colors.white,
                  size: 64,
                  shadows: [
                    Shadow(color: Colors.black45, blurRadius: 8),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _videoController?.dispose();
                    _videoController = null;
                    _selectedVideo = null;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                  child: const Icon(Icons.close, color: Colors.white, size: 20),
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: VideoProgressIndicator(
                _videoController!,
                allowScrubbing: true,
                colors: const VideoProgressColors(
                  playedColor: Colors.blue,
                  bufferedColor: Colors.white30,
                  backgroundColor: Colors.white10,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Create Post", style: TextStyle(color: Colors.black)),
      
      actions: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: _isUploading 
            ? const CircularProgressIndicator() 
            : ElevatedButton(
                onPressed: isPostEnabled 
                  ? () async {
                      setState(() => _isUploading = true);
                      
                      try {
                       await _postService.createPost(
                          _controller.text,
                          _selectedImages,
                          video: _selectedVideo, 
                        );
                        
                        if (mounted) {
                          // ignore: use_build_context_synchronously
                          Navigator.pop(context, true); 
                        }
                      } catch (e) {
                     
                        // ignore: use_build_context_synchronously
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Error: $e")),
                        );
                      } finally {
                        if (mounted) setState(() => _isUploading = false);
                      }
                    } 
                  : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isPostEnabled ? const Color.fromARGB(255, 11, 143, 232) : Colors.grey[200],
                ),
                child: const Text("Post"),
              ),
        )
      ],
      ),
      body: Column(
        children: [
          
          Consumer<ProfileProvider>(
            builder: (context, profileProvider, _) {
              final user = profileProvider.currentUser;
              final avatarUrl = resolveImageUrl(user?.avatarUrl);
              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: const Color(0xFFF0F0F0),
                      backgroundImage: avatarUrl != null ? NetworkImage(avatarUrl) : null,
                      child: avatarUrl == null
                          ? const Icon(Icons.person, color: Colors.grey, size: 24)
                          : null,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      user?.displayName ?? "...",
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ],
                ),
              );
            },
          ),
          
          Expanded(
            child: ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: TextField(
                    controller: _controller,
                    maxLines: null,
                    decoration: const InputDecoration(
                      hintText: "What do you want to talk about?",
                      border: InputBorder.none,
                    ),
                  ),
                ),
                _buildImageGrid(), 
                _buildVideoPreview(),          
              ],
            ),
          ),

          Container(
  // កាត់បន្ថយ padding ជុំវិញ
  padding: const EdgeInsets.only(left: 16, right: 16, top: 10, bottom: 20), 
  decoration: BoxDecoration(
    border: Border(top: BorderSide(color: Colors.grey[200]!))
  ),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min, 
    children: [
      const Text("Add to your post", style: TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 8), 
      GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        childAspectRatio: 3.5, 
        mainAxisSpacing: 8,    
        crossAxisSpacing: 8,  

        children: [
          GestureDetector(
            onTap: () async {
              showModalBottomSheet(
                context: context,
                builder: (ctx) => SafeArea(
                  child: Wrap(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.photo),
                        title: const Text("Photo"),
                        onTap: () {
                          Navigator.pop(ctx);
                          _pickMultipleImages();
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.videocam),
                        title: const Text("Video"),
                        onTap: () {
                          Navigator.pop(ctx);
                          _pickVideo();
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
            child: _buildOption(Icons.image, "Photo/Video", Colors.blue),
          ),
          _buildOption(Icons.gif, "Gif", Colors.blue),
          _buildOption(Icons.list, "Poll", Colors.green),
          _buildOption(Icons.card_membership, "Adoption", Colors.red),
          _buildOption(Icons.emoji_events, "Lost Notice", Colors.orange),
          _buildOption(Icons.mail, "Event", Colors.purple),
        ],
      ),
    ],
  ),
),
        ],
      ),
    );
  }

  Widget _buildOption(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(8)),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}