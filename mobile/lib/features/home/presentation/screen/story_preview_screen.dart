import 'dart:io';

import 'package:elearning_social_mobile/features/home/data/services/story_service.dart';
import 'package:flutter/material.dart';

class StoryPreviewScreen extends StatefulWidget {
  const StoryPreviewScreen({super.key, required this.imageFile});

  final File imageFile;

  @override
  State<StoryPreviewScreen> createState() => _StoryPreviewScreenState();
}

class _StoryPreviewScreenState extends State<StoryPreviewScreen> {
  final StoryService _storyService = StoryService();
  bool _isUploading = false;

  Future<void> _share() async {
    setState(() => _isUploading = true);
    try {
      await _storyService.createStory(widget.imageFile);
      if (mounted) Navigator.popUntil(context, (route) => route.isFirst);
    } catch (error) {
      if (!mounted) return;
      final message = error.toString().replaceFirst('Exception: ', '');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not post your story: $message')),
      );
      setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.file(widget.imageFile, fit: BoxFit.contain),
          Positioned(
            top: MediaQuery.paddingOf(context).top + 12,
            left: 16,
            child: IconButton(
              onPressed: _isUploading ? null : () => Navigator.pop(context),
              icon: const Icon(Icons.close, color: Colors.white),
              style: IconButton.styleFrom(backgroundColor: Colors.black45),
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: MediaQuery.paddingOf(context).bottom + 20,
            child: FilledButton.icon(
              onPressed: _isUploading ? null : _share,
              icon: _isUploading
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.add_circle_outline),
              label: Text(
                _isUploading ? 'Posting story…' : 'Share to your story',
              ),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF087ED5),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
