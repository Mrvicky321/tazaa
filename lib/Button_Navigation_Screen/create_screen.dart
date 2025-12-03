import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';

class CreateScreen extends StatefulWidget {
  const CreateScreen({super.key});

  @override
  State<CreateScreen> createState() => _CreateScreenState();
}

class _CreateScreenState extends State<CreateScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ImagePicker _picker = ImagePicker();

  // Image specific
  File? _imageFile;

  // Video specific
  File? _videoFile;
  VideoPlayerController? _videoController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    // This ensures the camera opens right after the screen is built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _openCamera();
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _videoController?.dispose();
    super.dispose();
  }

  Future<void> _openCamera({bool forVideo = false}) async {
    // Resetting the other file type to null to ensure a clean state
    if (forVideo) {
      setState(() {
        _imageFile = null;
      });
      final XFile? video = await _picker.pickVideo(source: ImageSource.camera);
      if (video != null) {
        _videoFile = File(video.path);
        _videoController?.dispose(); // Dispose previous controller if any
        _videoController = VideoPlayerController.file(_videoFile!)
          ..initialize().then((_) {
            if (mounted) {
              setState(() {}); // Update UI when video is initialized
              _videoController!.play();
              _videoController!.setLooping(true);
            }
          });
      }
    } else {
      // Clean up video state
      _videoController?.dispose();
      setState(() {
        _videoFile = null;
        _videoController = null;
      });
      final XFile? photo = await _picker.pickImage(source: ImageSource.camera);
      if (photo != null) {
        setState(() {
          _imageFile = File(photo.path);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A3C71),
        title: const Text('Create Post'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Photo'),
            Tab(text: 'Video'),
          ],
          onTap: (index) {
            if (index == 0) {
              _openCamera(forVideo: false);
            } else {
              _openCamera(forVideo: true);
            }
          },
        ),
      ),
      body: TabBarView(
        physics: const NeverScrollableScrollPhysics(), // To prevent swipe gesture
        controller: _tabController,
        children: [
          // Photo Tab
          _buildPhotoTab(),
          // Video Tab
          _buildVideoTab(),
        ],
      ),
    );
  }

  Widget _buildPhotoTab() {
    if (_imageFile == null) {
      return _buildPlaceholder('No photo captured.', () => _openCamera(forVideo: false));
    }
    return _buildMediaPreview(
      child: Image.file(
        _imageFile!,
        fit: BoxFit.contain,
      ),
      onRetake: () => _openCamera(forVideo: false),
    );
  }

  Widget _buildVideoTab() {
    if (_videoFile == null ||
        _videoController == null ||
        !_videoController!.value.isInitialized) {
      return _buildPlaceholder('No video captured.', () => _openCamera(forVideo: true));
    }
    return _buildMediaPreview(
      child: AspectRatio(
        aspectRatio: _videoController!.value.aspectRatio,
        child: VideoPlayer(_videoController!),
      ),
      onRetake: () => _openCamera(forVideo: true),
    );
  }

  Widget _buildPlaceholder(String text, VoidCallback onPressed) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(text),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: onPressed,
            child: const Text('Open Camera'),
          ),
        ],
      ),
    );
  }

  Widget _buildMediaPreview({required Widget child, required VoidCallback onRetake}) {
    return Column(
      children: [
        const SizedBox(height: 20),
        Expanded(
          child: SizedBox(
            width: double.infinity,
            child: child,
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            ElevatedButton.icon(
              onPressed: onRetake,
              icon: const Icon(Icons.camera_alt),
              label: const Text('Retake'),
            ),
            ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Post created!')),
                );
              },
              icon: const Icon(Icons.check),
              label: const Text('Post'),
            ),
          ],
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}
