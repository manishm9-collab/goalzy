import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class SelectMediaPage extends StatelessWidget {
  // Callback to send the selected file back to CreatePostScreen
  final Function(File) onMediaSelected;

  const SelectMediaPage({
    super.key, 
    required this.onMediaSelected
  });

  // Helper function to handle the actual picking of the video/image
  Future<void> _pickMediaFromGallery() async {
    final picker = ImagePicker();
    // In a sports app, we focus on videos for "Reels"
    final XFile? video = await picker.pickVideo(source: ImageSource.gallery);
    
    if (video != null) {
      onMediaSelected(File(video.path)); // This sends the file to the parent
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // 1. Preview Area
        // This is the large top area from your UI design
        Container(
          height: 350,
          width: double.infinity,
          color: Colors.grey.shade900,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.play_circle_outline, size: 60, color: Colors.grey.shade700),
                const SizedBox(height: 12),
                Text(
                  "Select a highlight video",
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
        ),

        // 2. Gallery Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Recents",
                style: TextStyle(
                  color: Colors.white, 
                  fontWeight: FontWeight.bold,
                  fontSize: 16
                ),
              ),
              // We make the icon clickable to open the native gallery
              IconButton(
                icon: const Icon(Icons.collections, color: Colors.white),
                onPressed: _pickMediaFromGallery,
              ),
            ],
          ),
        ),

        // 3. Gallery Grid
        // This mimics the Instagram/TikTok style gallery grid
        Expanded(
          child: GridView.builder(
            padding: EdgeInsets.zero,
            itemCount: 21, // Static number for UI placeholder
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 2,
              mainAxisSpacing: 2,
            ),
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: _pickMediaFromGallery, // Trigger picker on tap
                child: Container(
                  color: Colors.grey.shade800,
                  child: Stack(
                    children: [
                      const Center(
                        child: Icon(Icons.video_library_outlined, color: Colors.white24),
                      ),
                      // Small indicator to show it's a grid item
                      Positioned(
                        bottom: 4,
                        right: 4,
                        child: Text(
                          "${index + 1}:00", // Placeholder for video duration
                          style: const TextStyle(color: Colors.white, fontSize: 10),
                        ),
                      )
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        
        // Bottom Action Hint
        Container(
          padding: const EdgeInsets.all(8),
          color: Colors.black,
          child: const Text(
            "Tap an item to open your gallery",
            style: TextStyle(color: Colors.greenAccent, fontSize: 12),
          ),
        )
      ],
    );
  }
}