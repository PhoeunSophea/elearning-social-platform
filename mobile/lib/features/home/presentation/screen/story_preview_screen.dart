import 'dart:io';
import 'package:flutter/material.dart';
import 'package:elearning_social_mobile/features/home/data/services/story_service.dart';

class StoryPreviewScreen extends StatefulWidget {
  const StoryPreviewScreen({super.key, required this.imageFile});

  final File imageFile;

  @override
  State<StoryPreviewScreen> createState() => _StoryPreviewScreenState();
}

class _StoryText {
  final String text;
  final Offset offset;
  _StoryText({required this.text, required this.offset});
  _StoryText copyWith({Offset? offset}) => _StoryText(text: text, offset: offset ?? this.offset);
}

class _StoryPreviewScreenState extends State<StoryPreviewScreen> {
  final StoryService _storyService = StoryService();
  bool _isUploading = false;
  final List<_StoryText> _texts = [];

  Future<void> _addText() async {
    final text = await showDialog<String>(
      context: context,
      builder: (context) {
        final ctrl = TextEditingController();
        return AlertDialog(
          content: TextField(
            controller: ctrl,
            autofocus: true,
            decoration: const InputDecoration(hintText: 'Type something...'),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            TextButton(onPressed: () => Navigator.pop(context, ctrl.text), child: const Text('Add')),
          ],
        );
      },
    );
    if (text != null && text.trim().isNotEmpty) {
      setState(() => _texts.add(_StoryText(text: text, offset: const Offset(100, 200))));
    }
  }

  Future<void> _share() async {
    setState(() => _isUploading = true);
    try {
      await _storyService.createStory(widget.imageFile);
      if (mounted) {
        Navigator.popUntil(context, (route) => route.isFirst);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to post story: $e')),
        );
        setState(() => _isUploading = false);
      }
    }
  }

  Widget _sideIcon(String label, IconData icon, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 24),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 14)),
            const SizedBox(width: 12),
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(color: Colors.black38, shape: BoxShape.circle),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
          ],
        ),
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
          Image.file(widget.imageFile, fit: BoxFit.cover),

          // Draggable text overlays
          for (int i = 0; i < _texts.length; i++)
            Positioned(
              left: _texts[i].offset.dx,
              top: _texts[i].offset.dy,
              child: GestureDetector(
                onPanUpdate: (details) {
                  setState(() {
                    _texts[i] = _texts[i].copyWith(offset: _texts[i].offset + details.delta);
                  });
                },
                child: Text(
                  _texts[i].text,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    shadows: [Shadow(blurRadius: 6, color: Colors.black)],
                  ),
                ),
              ),
            ),

          // Close (X)
          Positioned(
            top: 50,
            left: 16,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: const Icon(Icons.close, color: Colors.white, size: 28),
            ),
          ),

          // Side toolbar (Text ដំណើរការ, ផ្សេងទៀត UI ប៉ុណ្ណោះ)
          Positioned(
            top: 120,
            right: 16,
            child: Column(
              children: [
                _sideIcon('Text', Icons.text_fields, onTap: _addText),
                _sideIcon('Boomerang', Icons.all_inclusive),
                _sideIcon('Layout', Icons.dashboard_outlined),
                _sideIcon('Stickers', Icons.emoji_emotions_outlined),
                _sideIcon('Effects', Icons.auto_awesome),
                _sideIcon('Link', Icons.link),
              ],
            ),
          ),

          // Bottom: capture-style circle removed, replaced with Post/Story/Live selector
          Positioned(
            bottom: 90,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('POST', style: TextStyle(color: Colors.white54, fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(width: 6),
                const Text('|', style: TextStyle(color: Colors.white24)),
                const SizedBox(width: 6),
                Text(
                  'STORY',
                  style: TextStyle(
                    color: const Color(0xFF7B68EE),
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 6),
                const Text('|', style: TextStyle(color: Colors.white24)),
                const SizedBox(width: 6),
                const Text('LIVE', style: TextStyle(color: Colors.white54, fontSize: 13, fontWeight: FontWeight.w600)),
              ],
            ),
          ),

          // Bottom row: Edit (ឆ្វេង) + Share/Upload button (ស្តាំ)
          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Edit', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
                GestureDetector(
                  onTap: _isUploading ? null : _share,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    child: _isUploading
                        ? const Padding(
                            padding: EdgeInsets.all(12),
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                          )
                        : const Icon(Icons.ios_share, color: Colors.black, size: 20),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}