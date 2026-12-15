import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:elearning_social_mobile/features/home/presentation/screen/story_preview_screen.dart';

class StoryCameraScreen extends StatefulWidget {
  const StoryCameraScreen({super.key});

  @override
  State<StoryCameraScreen> createState() => _StoryCameraScreenState();
}

class _StoryCameraScreenState extends State<StoryCameraScreen> {
  final ImagePicker _picker = ImagePicker();
  bool _isOpeningPicker = false;

  Future<void> _pickImage(ImageSource source) async {
    if (_isOpeningPicker) return;
    setState(() => _isOpeningPicker = true);
    try {
      final picked = await _picker.pickImage(
        source: source,
        imageQuality: 90,
        maxWidth: 2160,
      );
      if (!mounted) return;
      if (picked != null) _goToPreview(File(picked.path));
    } on PlatformException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.message ?? 'Could not open the image picker.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _isOpeningPicker = false);
    }
  }

  Future<void> _pickFromGallery() => _pickImage(ImageSource.gallery);

  Future<void> _takePhoto() => _pickImage(ImageSource.camera);

  void _goToPreview(File imageFile) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => StoryPreviewScreen(imageFile: imageFile),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Use the native camera so this screen never presents a fake black preview.
          Container(color: const Color(0xFF111111)),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(
                  Icons.camera_alt_outlined,
                  color: Colors.white70,
                  size: 42,
                ),
                SizedBox(height: 12),
                Text(
                  'Take a photo or choose one from your gallery',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 15),
                ),
              ],
            ),
          ),

          // Close button
          Positioned(
            top: 50,
            left: 16,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: const Icon(Icons.close, color: Colors.white, size: 28),
            ),
          ),

          // Bottom controls: gallery | capture (→ opens gallery) | balance
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: _isOpeningPicker ? null : _pickFromGallery,
                  child: Container(
                    width: 46,
                    height: 46,
                    margin: const EdgeInsets.only(right: 60),
                    decoration: BoxDecoration(
                      color: Colors.black45,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.photo_library_outlined,
                      color: Colors.white,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: _isOpeningPicker ? null : _takePhoto,
                  child: Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 4),
                    ),
                    child: Container(
                      margin: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 60),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
