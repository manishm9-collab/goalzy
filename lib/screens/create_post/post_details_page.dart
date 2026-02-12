import 'dart:io';
import 'package:flutter/material.dart';

class PostDetailsPage extends StatelessWidget {
  // 1. Receive the controller and file from the Parent (CreatePostScreen)
  final TextEditingController controller;
  final File? file;

  const PostDetailsPage({
    super.key, 
    required this.controller, 
    this.file,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // --- 2. Media Thumbnail & Caption Section ---
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Show a small preview of the video/image being posted
              if (file != null)
                Container(
                  height: 80,
                  width: 80,
                  decoration: BoxDecoration(
                    color: Colors.grey[900],
                    borderRadius: BorderRadius.circular(8),
                    image: DecorationImage(
                      // Note: For video thumbnails, you'd usually use a generated image
                      // For now, this acts as the placeholder for the file
                      image: FileImage(file!), 
                      fit: BoxFit.cover,
                      colorFilter: ColorFilter.mode(
                        Colors.black.withOpacity(0.3), 
                        BlendMode.darken
                      ),
                    ),
                  ),
                  child: const Icon(Icons.play_arrow, color: Colors.white),
                )
              else
                Container(
                  height: 80,
                  width: 80,
                  decoration: BoxDecoration(
                    color: Colors.grey[900],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.image, color: Colors.grey),
                ),

              const SizedBox(width: 12),

              // The Text Input connected to your Firestore Logic
              Expanded(
                child: TextField(
                  controller: controller, // Essential: This links to your backend
                  maxLines: 3,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    hintText: "Write a caption about this highlight...",
                    hintStyle: TextStyle(color: Colors.grey),
                    border: InputBorder.none,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),
          const Divider(color: Colors.white10),

          // --- 3. Social & Metadata Options ---
          _option(Icons.alternate_email, "Tag players", color: Colors.blueAccent),
          _option(Icons.location_on, "Add location", color: Colors.greenAccent),
          _option(Icons.tag, "Add hashtags", color: Colors.orangeAccent),
          _option(Icons.poll, "Add poll", color: Colors.purpleAccent),
          _option(Icons.smart_toy, "Add AI label", color: Colors.grey),

          const SizedBox(height: 20),
          const Divider(color: Colors.white10),

          // --- 4. Settings Section ---
          SwitchListTile(
            value: true, // Default to true for better engagement
            onChanged: (val) {
              // Logic to toggle cross-platform sharing
            },
            title: const Text(
              "Share to Instagram",
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
            secondary: const Icon(Icons.share, color: Colors.pinkAccent),
            activeThumbColor: const Color(0xFF00E676),
          ),

          const SizedBox(height: 20),
          
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              "Your post will be visible to everyone in the Goalzy community.",
              style: TextStyle(color: Colors.grey, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  // Helper widget for the options list
  Widget _option(IconData icon, String text, {required Color color}) {
    return ListTile(
      onTap: () {
        // Handle option tap
      },
      leading: Icon(icon, color: color),
      title: Text(
        text,
        style: const TextStyle(color: Colors.white, fontSize: 16),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
    );
  }
}