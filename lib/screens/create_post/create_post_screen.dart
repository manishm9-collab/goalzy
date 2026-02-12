import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

// Import your sub-pages
import 'select_media_page.dart';
import 'edit_media_page.dart';
import 'post_details_page.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final PageController _pageController = PageController();
  int currentPage = 0;
  bool _isUploading = false;

  File? _selectedMedia;
  final TextEditingController _captionController = TextEditingController();
  final String _uid = FirebaseAuth.instance.currentUser!.uid;

  // 🔥 ENTER YOUR CLOUDINARY DETAILS HERE
  static const String cloudName = "dprvobudu";
  static const String uploadPreset = "goalzy";

  void nextPage() {
    if (currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.ease,
      );
    }
  }

  void previousPage() {
    if (currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.ease,
      );
    }
  }

  Future<void> handleMediaSelection() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickVideo(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _selectedMedia = File(pickedFile.path);
      });
      nextPage();
    }
  }

  Future<void> _sharePost() async {
    if (_selectedMedia == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a video first")),
      );
      return;
    }

    setState(() => _isUploading = true);

    try {
      String postId = DateTime.now().millisecondsSinceEpoch.toString();

      final uri = Uri.parse(
        "https://api.cloudinary.com/v1_1/$cloudName/video/upload",
      );

      var request = http.MultipartRequest("POST", uri);

      request.fields['upload_preset'] = uploadPreset;

      request.files.add(
        await http.MultipartFile.fromPath(
          'file',
          _selectedMedia!.path,
        ),
      );

      var response = await request.send();

      if (response.statusCode != 200) {
        throw Exception("Cloudinary upload failed (${response.statusCode})");
      }

      var responseData = await response.stream.bytesToString();
      var jsonData = json.decode(responseData);

      String videoUrl = jsonData['secure_url'];

      // 🔥 Auto optimize video
      videoUrl = videoUrl.replaceFirst(
        '/upload/',
        '/upload/q_auto,f_auto/',
      );

      await FirebaseFirestore.instance.collection('posts').doc(postId).set({
        'postId': postId,
        'userId': _uid,
        'mediaUrl': videoUrl,
        'mediaType': 'video',
        'caption': _captionController.text.trim(),
        'district': 'Manchester Central',
        'createdAt': FieldValue.serverTimestamp(),
        'likes': 0,
      });

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Upload failed: $e")),
      );
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            currentPage == 0 ? Icons.close : Icons.arrow_back,
            color: Colors.white,
          ),
          onPressed:
              currentPage == 0 ? () => Navigator.pop(context) : previousPage,
        ),
        title: const Text(
          "New post",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          if (currentPage < 2)
            TextButton(
              onPressed: _selectedMedia == null && currentPage == 0
                  ? handleMediaSelection
                  : nextPage,
              child: const Text(
                "Next",
                style: TextStyle(
                  color: Color(0xFF00E676),
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          else
            TextButton(
              onPressed: _isUploading ? null : _sharePost,
              child: Text(
                _isUploading ? "Uploading..." : "Share",
                style: const TextStyle(
                  color: Color(0xFF00E676),
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            )
        ],
      ),
      body: Stack(
        children: [
          PageView(
            controller: _pageController,
            physics: const NeverScrollableScrollPhysics(),
            onPageChanged: (index) => setState(() => currentPage = index),
            children: [
              SelectMediaPage(
                onMediaSelected: (file) {
                  setState(() => _selectedMedia = file);
                  nextPage();
                },
              ),
              EditMediaPage(file: _selectedMedia),
              PostDetailsPage(
                controller: _captionController,
                file: _selectedMedia,
              ),
            ],
          ),
          if (_isUploading)
            Container(
              color: Colors.black54,
              child: const Center(
                child: CircularProgressIndicator(
                  color: Color(0xFF00E676),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
