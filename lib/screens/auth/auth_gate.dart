import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:goalzy/screens/feed/feed_page.dart';

import 'login_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      // ✅ User is logged in
      return const FeedPage();
    } else {
      // ❌ Not logged in
      return const LoginScreen();
    }
  }
}
