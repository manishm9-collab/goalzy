import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/post_model.dart';

class FeedService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ✅ GET ALL POSTS (Global Feed)
  Stream<List<PostModel>> getGlobalFeed() {
    return _firestore
        .collection('posts')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => PostModel.fromFirestore(doc))
            .toList());
  }

  // ✅ GET DISTRICT POSTS (Local Feed)
  // NOTE: This will require a separate composite index in Firebase!
  Stream<List<PostModel>> getDistrictFeed(String district) {
    return _firestore
        .collection('posts')
        .where('district', isEqualTo: district)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => PostModel.fromFirestore(doc))
            .toList());
  }

  // ✅ UPLOAD POST
  Future<void> uploadPost(PostModel post) async {
    try {
      await _firestore.collection('posts').add(post.toFirestore());
    } catch (e) {
      print("Error uploading post: $e");
      rethrow;
    }
  }
}