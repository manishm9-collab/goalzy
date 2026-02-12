import 'package:flutter/material.dart';
import 'package:goalzy/services/like_service.dart';
import '../services/follow_service.dart';

class FollowButton extends StatelessWidget {
  final String targetUid;

  const FollowButton({super.key, required this.targetUid});

  @override
  Widget build(BuildContext context) {
    final followService = FollowService();
    final likeService = LikeService();


    return StreamBuilder<bool>(
      stream: followService.isFollowing(targetUid),
      builder: (context, snapshot) {
        final isFollowing = snapshot.data ?? false;

        return ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor:
                isFollowing ? Colors.grey : Colors.blue,
          ),
          onPressed: () async {
            if (isFollowing) {
              await followService.unfollowUser(targetUid);
            } else {
              await followService.followUser(targetUid);
            }
          },
          child: Text(
            isFollowing ? "Following" : "Follow",
          ),
        );
      },
    );
  }
}
