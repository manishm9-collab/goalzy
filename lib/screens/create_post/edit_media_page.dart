import 'dart:io';
import 'package:flutter/material.dart';
// Note: You will need the video_player package for the actual preview logic
// import 'package:video_player/video_player.dart'; 

class EditMediaPage extends StatelessWidget {
  // 1. Receive the file from the Parent (CreatePostScreen)
  final File? file;

  const EditMediaPage({
    super.key, 
    this.file
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // --- 2. Main Preview Area ---
        Expanded(
          child: Container(
            width: double.infinity,
            color: Colors.black,
            child: file == null
                ? const Center(
                    child: Text(
                      "No media selected",
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : Stack(
                    alignment: Alignment.center,
                    children: [
                      // Placeholder for VideoPlayer or Image.file
                      // Once you set up video_player, you'd place the VideoPlayer(controller) here
                      const Icon(
                        Icons.play_circle_fill,
                        color: Colors.white54,
                        size: 80,
                      ),
                      
                      // Status Overlay
                      Positioned(
                        bottom: 20,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            "Preview Mode",
                            style: TextStyle(color: Colors.white, fontSize: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),

        // --- 3. Editing Tools Section ---
        Container(
          height: 120,
          decoration: BoxDecoration(
            color: Colors.grey.shade900,
            border: const Border(
              top: BorderSide(color: Colors.white10, width: 0.5),
            ),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: ListView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            children: [
              const SizedBox(width: 8),
              _editOption(Icons.tune, "Adjust"),
              _editOption(Icons.auto_awesome, "Filters"),
              _editOption(Icons.content_cut, "Trim"), // Changed to Trim for sports videos
              _editOption(Icons.music_note, "Audio"),
              _editOption(Icons.speed, "Slow-mo"), // Added for sports highlights
              _editOption(Icons.text_fields, "Text"),
              const SizedBox(width: 8),
            ],
          ),
        ),
      ],
    );
  }

  // --- 4. Tool Item Helper Widget ---
  Widget _editOption(IconData icon, String label) {
    return InkWell(
      onTap: () {
        // Logic for specific edit tool would go here
        debugPrint("Selected tool: $label");
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}