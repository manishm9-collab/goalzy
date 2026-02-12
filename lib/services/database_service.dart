import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DatabaseService {
  final String uid = FirebaseAuth.instance.currentUser!.uid;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // This function saves the text data to the 'users' collection
  Future<void> saveUserProfile({
    required String name,
    required String age,
    required String position,
    required String district,
  }) async {
    try {
      await _db.collection('users').doc(uid).set({
        'name': name,
        'age': age,
        'position': position,
        'district': district,
        'createdAt': FieldValue.serverTimestamp(), // Sets the time on the server
      }, SetOptions(merge: true)); // 'merge: true' ensures you don't overwrite other fields
      
      print("User Data Saved Successfully!");
    } catch (e) {
      print("Error saving user: $e");
    }
  }
}