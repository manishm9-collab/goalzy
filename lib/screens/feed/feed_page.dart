import 'package:flutter/material.dart';
import '../../models/post_model.dart';
import '../../services/feed_service.dart';
import 'feed_card.dart';

class FeedPage extends StatelessWidget {
  const FeedPage({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. Initialize the service
    final FeedService feedService = FeedService();

    return Scaffold(
      backgroundColor: Colors.black,
      // Optional AppBar - can be removed for a true full-screen experience
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "GOALZY FEED",
          style: TextStyle(
            color: Color(0xFF00E676),
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
      ),
      body: StreamBuilder<List<PostModel>>(
        // 2. Use the Service Stream (Returns List<PostModel>)
        stream: feedService.getGlobalFeed(), 
        builder: (context, snapshot) {
          
          // --- LOADING STATE ---
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF00E676)),
            );
          }

          // --- ERROR STATE ---
          if (snapshot.hasError) {
            return const Center(
              child: Text(
                "Error loading feed. Please try again.",
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          // --- EMPTY STATE ---
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.videocam_off_outlined, color: Colors.grey, size: 50),
                  const SizedBox(height: 16),
                  const Text(
                    "No posts yet. Be the first to post!",
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ],
              ),
            );
          }

          // 3. Extract the list of models
          final List<PostModel> posts = snapshot.data!;

          // 4. Vertical TikTok-style PageView
          return PageView.builder(
            scrollDirection: Axis.vertical,
            itemCount: posts.length,
            itemBuilder: (context, index) {
              final post = posts[index];

              // ✅ Mapping PostModel properties to FeedCard
              return FeedCard(
                postId: post.postId,
                userId: post.userId,
                username: post.caption.isNotEmpty ? post.caption : "Athlete", 
                clubName: post.sport,
                location: post.district,
                mediaUrl: post.mediaUrl,
                likes: post.likesCount,
              );
            },
          );
        },
      ),
    );
  }
}