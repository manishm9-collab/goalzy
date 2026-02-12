import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CommentService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String _currentUid = FirebaseAuth.instance.currentUser?.uid ?? "";

  // ✅ Add a comment to a specific post
  Future<void> postComment(String postId, String text) async {
    if (text.trim().isEmpty) return;

    await _db.collection('posts').doc(postId).collection('comments').add({
      'userId': _currentUid,
      'text': text.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });

    // Increment comment count on the post document
    await _db.collection('posts').doc(postId).update({
      'commentsCount': FieldValue.increment(1),
    });
  }

  // ✅ Stream of comments for a specific post
  Stream<QuerySnapshot> getComments(String postId) {
    return _db
        .collection('posts')
        .doc(postId)
        .collection('comments')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }
}