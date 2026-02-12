import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String age;
  final String position;
  final String district;
  final String profileImage;

  // 🔥 Startup required fields
  final int followersCount;
  final int followingCount;

  UserModel({
    required this.uid,
    required this.name,
    required this.age,
    required this.position,
    required this.district,
    required this.profileImage,
    required this.followersCount,
    required this.followingCount,
  });

  factory UserModel.fromDocument(DocumentSnapshot doc) {
    final Map<String, dynamic> data =
        doc.data() as Map<String, dynamic>? ?? {};

    return UserModel(
      uid: doc.id,
      name: data['name'] ?? 'New Athlete',
      age: data['age']?.toString() ?? '',
      position: data['position'] ?? 'Player',
      district: data['district'] ?? 'Location',

      profileImage:
          (data['profileImage'] != null && data['profileImage'] != '')
              ? data['profileImage']
              : 'https://images.unsplash.com/photo-1521412644187-c49fa049e84d',

      // 🔥 Default 0 if not present
      followersCount: data['followersCount'] ?? 0,
      followingCount: data['followingCount'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'age': age,
      'position': position,
      'district': district,
      'profileImage': profileImage,
      'followersCount': followersCount,
      'followingCount': followingCount,
    };
  }
}
