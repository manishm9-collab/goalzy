import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/user_model.dart';
import 'followers_screen.dart';
import 'following_screen.dart';
import 'edit_profile_screen.dart';
import 'profile_settings.dart'; // ✅ IMPORT SETTINGS
import '../../widgets/follow_button.dart'; // ✅ IMPORT FOLLOW BUTTON

class ProfileScreen extends StatelessWidget {
  final String userId; // ✅ The specific profile we are viewing

  const ProfileScreen({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    final String? currentUserId = FirebaseAuth.instance.currentUser?.uid;

    if (currentUserId == null) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Text("User not logged in", style: TextStyle(color: Colors.white)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Profile",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          // ✅ IF OWN PROFILE, SHOW SETTINGS INSTEAD OF NOTIFICATIONS
          if (currentUserId == userId)
            IconButton(
              icon: const Icon(Icons.settings_outlined, color: Colors.white),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProfileSettingsScreen()),
                );
              },
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(userId) // ✅ Load profile of the viewed user
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF00E676)),
            );
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Profile not found.",
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  const SizedBox(height: 20),
                  if (currentUserId == userId)
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00E676),
                        foregroundColor: Colors.black,
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                        );
                      },
                      child: const Text("CREATE PROFILE",
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                ],
              ),
            );
          }

          UserModel userData = UserModel.fromDocument(snapshot.data!);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // --- PROFILE HEADER ---
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.grey[900],
                  backgroundImage: (userData.profileImage.isNotEmpty)
                      ? NetworkImage(userData.profileImage)
                      : null,
                  child: userData.profileImage.isEmpty
                      ? const Icon(Icons.person, size: 50, color: Colors.white)
                      : null,
                ),
                const SizedBox(height: 12),
                Text(
                  userData.name.isEmpty ? "New Athlete" : userData.name,
                  style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                ),
                const SizedBox(height: 6),
                Text(
                  '${userData.age} years • ${userData.position} • Pro Player',
                  style: const TextStyle(color: Colors.grey, fontSize: 14),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.location_on,
                        color: Color(0xFF00E676), size: 16),
                    const SizedBox(width: 4),
                    Text(
                      userData.district.isEmpty ? "Add Location" : userData.district,
                      style: const TextStyle(
                          color: Color(0xFF00E676),
                          fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // --- STATS ROW ---
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _stat('Posts', '28'),
                    GestureDetector(
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => FollowersScreen(userId: userId))), // ✅ UPDATED
                      child: _stat('Fans', '1247'),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => FollowingScreen(userId: userId))), // ✅ UPDATED
                      child: _stat('Following', '342'),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // --- ACTION BUTTONS ---
                if (currentUserId == userId)
                  // OWN PROFILE → SHOW EDIT BUTTON
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00E676),
                            foregroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const EditProfileScreen()),
                            );
                          },
                          child: const Text('Edit Profile',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  )
                else
                  // OTHER USER PROFILE → SHOW FOLLOW BUTTON
                  Row(
                    children: [
                      Expanded(
                        child: FollowButton(
                          targetUid: userId,
                        ),
                      ),
                    ],
                  ),

                const SizedBox(height: 30),

                // --- ACHIEVEMENTS SECTION ---
                _sectionTitle('Achievements'),
                _achievementsRow(),
                
                const SizedBox(height: 30),

                // --- POSTS GRID SECTION ---
                _sectionTitle('All Posts'),
                _postsGrid(userId), // ✅ Pass userId to fetch real posts
                
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _stat(String label, String value) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
      ],
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(title,
            style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Colors.white)),
      ),
    );
  }

  Widget _achievementsRow() {
    return SizedBox(
      height: 140,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 5,
        itemBuilder: (context, index) {
          final achievements = [
            {'icon': Icons.emoji_events, 'label': 'Top Scorer'},
            {'icon': Icons.verified, 'label': 'Pro Badge'},
            {'icon': Icons.workspace_premium, 'label': 'MVP'},
            {'icon': Icons.military_tech, 'label': 'Champion'},
            {'icon': Icons.star, 'label': 'Rising Star'},
          ];

          return Container(
            width: 110,
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.grey[900],
              border: Border.all(
                color: const Color(0xFF00E676).withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  achievements[index]['icon'] as IconData,
                  color: const Color(0xFF00E676),
                  size: 40,
                ),
                const SizedBox(height: 8),
                Text(
                  achievements[index]['label'] as String,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _postsGrid(String userId) {
    // ✅ This is prepared to fetch real posts from your 'posts' collection
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('posts')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final posts = snapshot.data!.docs;

        if (posts.isEmpty) {
          return const Padding(
            padding: EdgeInsets.only(top: 40),
            child: Text("No posts yet", style: TextStyle(color: Colors.grey)),
          );
        }

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: posts.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 4,
            mainAxisSpacing: 4,
            childAspectRatio: 1.0,
          ),
          itemBuilder: (_, index) {
            final post = posts[index].data() as Map<String, dynamic>;
            return Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                color: Colors.grey[850],
                image: DecorationImage(
                  image: NetworkImage(post['mediaUrl'] ?? ''), // ✅ CLOUDINARY URL
                  fit: BoxFit.cover,
                ),
              ),
              child: const Align(
                alignment: Alignment.bottomRight,
                child: Padding(
                  padding: EdgeInsets.all(4.0),
                  child: Icon(Icons.play_arrow_outlined,
                      color: Colors.white, size: 16),
                ),
              ),
            );
          },
        );
      },
    );
  }
}