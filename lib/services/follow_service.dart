import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FollowService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String currentUid = FirebaseAuth.instance.currentUser!.uid;

  /// FOLLOW USER
  Future<void> followUser(String targetUid) async {
    if (currentUid == targetUid) return;

    final batch = _firestore.batch();

    final currentUserFollowingRef = _firestore
        .collection('users')
        .doc(currentUid)
        .collection('following')
        .doc(targetUid);

    final targetUserFollowerRef = _firestore
        .collection('users')
        .doc(targetUid)
        .collection('followers')
        .doc(currentUid);

    final currentUserRef =
        _firestore.collection('users').doc(currentUid);

    final targetUserRef =
        _firestore.collection('users').doc(targetUid);

    batch.set(currentUserFollowingRef, {
      'createdAt': FieldValue.serverTimestamp(),
    });

    batch.set(targetUserFollowerRef, {
      'createdAt': FieldValue.serverTimestamp(),
    });

    batch.update(currentUserRef, {
      'followingCount': FieldValue.increment(1),
    });

    batch.update(targetUserRef, {
      'followersCount': FieldValue.increment(1),
    });

    await batch.commit();
  }

  /// UNFOLLOW USER
  Future<void> unfollowUser(String targetUid) async {
    if (currentUid == targetUid) return;

    final batch = _firestore.batch();

    final currentUserFollowingRef = _firestore
        .collection('users')
        .doc(currentUid)
        .collection('following')
        .doc(targetUid);

    final targetUserFollowerRef = _firestore
        .collection('users')
        .doc(targetUid)
        .collection('followers')
        .doc(currentUid);

    final currentUserRef =
        _firestore.collection('users').doc(currentUid);

    final targetUserRef =
        _firestore.collection('users').doc(targetUid);

    batch.delete(currentUserFollowingRef);
    batch.delete(targetUserFollowerRef);

    batch.update(currentUserRef, {
      'followingCount': FieldValue.increment(-1),
    });

    batch.update(targetUserRef, {
      'followersCount': FieldValue.increment(-1),
    });

    await batch.commit();
  }

  /// CHECK IF FOLLOWING
  Stream<bool> isFollowing(String targetUid) {
    return _firestore
        .collection('users')
        .doc(currentUid)
        .collection('following')
        .doc(targetUid)
        .snapshots()
        .map((doc) => doc.exists);
  }
}
