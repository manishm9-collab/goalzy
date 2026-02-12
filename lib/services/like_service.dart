import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LikeService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String? currentUid = FirebaseAuth.instance.currentUser?.uid;

  Future<void> toggleLike(String postId) async {
    if (currentUid == null) return;

    final postRef = _firestore.collection('posts').doc(postId);
    final likeRef =
        postRef.collection('likes').doc(currentUid);

    final likeDoc = await likeRef.get();

    if (likeDoc.exists) {
      // 🔥 UNLIKE
      await likeRef.delete();
      await postRef.update({
        'likesCount': FieldValue.increment(-1),
      });
    } else {
      // 🔥 LIKE
      await likeRef.set({
        'likedAt': FieldValue.serverTimestamp(),
      });
      await postRef.update({
        'likesCount': FieldValue.increment(1),
      });
    }
  }

  Stream<bool> isLiked(String postId) {
    if (currentUid == null) {
      return const Stream.empty();
    }

    return _firestore
        .collection('posts')
        .doc(postId)
        .collection('likes')
        .doc(currentUid)
        .snapshots()
        .map((doc) => doc.exists);
  }
}
