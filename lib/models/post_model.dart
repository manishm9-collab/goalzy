import 'package:cloud_firestore/cloud_firestore.dart';

class PostModel {
  final String postId;
  final String userId;
  final String mediaUrl; // Cloudinary URL
  final String caption;
  final String district;
  final String sport;
  final int likesCount;
  final int commentsCount;
  final DateTime createdAt;

  PostModel({
    required this.postId,
    required this.userId,
    required this.mediaUrl,
    required this.caption,
    required this.district,
    required this.sport,
    this.likesCount = 0,
    this.commentsCount = 0,
    required this.createdAt,
  });

  // ✅ Convert Firestore Document to PostModel
  factory PostModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return PostModel(
      postId: doc.id,
      userId: data['userId'] ?? '',
      mediaUrl: data['mediaUrl'] ?? '',
      caption: data['caption'] ?? '',
      district: data['district'] ?? '',
      sport: data['sport'] ?? '',
      likesCount: data['likesCount'] ?? 0,
      commentsCount: data['commentsCount'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  // ✅ Convert PostModel to Map for Firestore upload
  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'mediaUrl': mediaUrl,
      'caption': caption,
      'district': district,
      'sport': sport,
      'likesCount': likesCount,
      'commentsCount': commentsCount,
      'createdAt': FieldValue.serverTimestamp(), // Always use server time
    };
  }
}