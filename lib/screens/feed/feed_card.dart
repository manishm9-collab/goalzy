import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart'; // ✅ Don't forget to add this to pubspec.yaml
import 'package:goalzy/widgets/comment_sheet.dart';
import '../profile/profile_screen.dart';
import '../../services/like_service.dart';

class FeedCard extends StatefulWidget {
  final String postId;
  final String userId;
  final String username;
  final String clubName;
  final String location;
  final String mediaUrl;
  final int likes;

  const FeedCard({
    super.key,
    required this.postId,
    required this.userId,
    required this.username,
    required this.clubName,
    required this.location,
    required this.mediaUrl,
    required this.likes,
  });

  @override
  State<FeedCard> createState() => _FeedCardState();
}

class _FeedCardState extends State<FeedCard> {
  bool isPlaying = true; // Default to true for auto-play
  final LikeService _likeService = LikeService();
  late int currentLikes;

  @override
  void initState() {
    super.initState();
    currentLikes = widget.likes;
  }

  // ✅ HELPER: Detects if media is Video or Image
  Widget _buildBackgroundMedia() {
    bool isVideo = widget.mediaUrl.contains('.mp4') || 
                   widget.mediaUrl.contains('/video/') || 
                   widget.mediaUrl.contains('.mov');

    if (isVideo) {
      return MyVideoPlayer(url: widget.mediaUrl, play: isPlaying);
    } else {
      return Image.network(
        widget.mediaUrl.isEmpty ? "https://picsum.photos/500/900" : widget.mediaUrl,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return const Center(child: CircularProgressIndicator(color: Color(0xFF00E676)));
        },
        errorBuilder: (context, error, stackTrace) {
          return Container(color: Colors.black, child: const Icon(Icons.error, color: Colors.white));
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AspectRatio(
        aspectRatio: 9 / 16,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            children: [
              // 🔹 Background Media (Auto-switches Image/Video)
              Positioned.fill(
                child: _buildBackgroundMedia(),
              ),

              // 🔹 Gradient Overlay for readability
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withOpacity(0.7),
                      ],
                      stops: const [0.6, 1.0],
                    ),
                  ),
                ),
              ),

              // ▶️ Play / Pause Logic (Gesture overlay)
              Positioned.fill(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      isPlaying = !isPlaying;
                    });
                  },
                  child: Center(
                    child: isPlaying 
                        ? const SizedBox.shrink() 
                        : Icon(Icons.play_arrow, size: 80, color: Colors.white.withOpacity(0.5)),
                  ),
                ),
              ),

              // ❤️ 💬 🔗 Right Side Actions
              Positioned(
                right: 12,
                bottom: 120,
                child: Column(
                  children: [
                    StreamBuilder<bool>(
                      stream: _likeService.isLiked(widget.postId),
                      builder: (context, snapshot) {
                        final liked = snapshot.data ?? false;
                        return Column(
                          children: [
                            IconButton(
                              iconSize: 32,
                              icon: Icon(
                                liked ? Icons.favorite : Icons.favorite_border,
                                color: liked ? Colors.red : Colors.white,
                              ),
                              onPressed: () {
                                _likeService.toggleLike(widget.postId);
                                setState(() {
                                  liked ? currentLikes-- : currentLikes++;
                                });
                              },
                            ),
                            Text(
                              currentLikes.toString(),
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    IconButton(
                      icon: const Icon(Icons.comment, color: Colors.white),
                      onPressed: () {
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (context) => CommentSheet(postId: widget.postId),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    IconButton(
                      icon: const Icon(Icons.share, color: Colors.white),
                      onPressed: () {},
                    ),
                  ],
                ),
              ),

              // 👤 Bottom Info Section
              Positioned(
                left: 16,
                bottom: 24,
                right: 80,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => ProfileScreen(userId: widget.userId)),
                        );
                      },
                      child: Text(
                        "@${widget.username}",
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.location_on, color: Color(0xFF00E676), size: 14),
                        const SizedBox(width: 4),
                        Text(
                          '${widget.location} • Maharashtra',
                          style: const TextStyle(color: Color(0xFF00E676), fontSize: 12, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.sports_soccer, color: Color(0xFF00E676), size: 14),
                        const SizedBox(width: 4),
                        Text(
                          widget.clubName,
                          style: const TextStyle(color: Color(0xFF00E676), fontSize: 12, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ✅ Separate Video Player Widget to handle Lifecycle
class MyVideoPlayer extends StatefulWidget {
  final String url;
  final bool play;
  const MyVideoPlayer({super.key, required this.url, required this.play});

  @override
  State<MyVideoPlayer> createState() => _MyVideoPlayerState();
}

class _MyVideoPlayerState extends State<MyVideoPlayer> {
  late VideoPlayerController _controller;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.url))
      ..initialize().then((_) {
        setState(() {
          _isInitialized = true;
          if (widget.play) _controller.play();
          _controller.setLooping(true);
        });
      });
  }

  @override
  void didUpdateWidget(MyVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.play != oldWidget.play) {
      widget.play ? _controller.play() : _controller.pause();
    }
  }

  @override
  void dispose() {
    _controller.dispose(); // ✅ Prevents memory leaks
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFF00E676)));
    }
    return SizedBox.expand(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: _controller.value.size.width,
          height: _controller.value.size.height,
          child: VideoPlayer(_controller),
        ),
      ),
    );
  }
}