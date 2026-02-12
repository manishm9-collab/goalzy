import 'package:flutter/material.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text(
          "Notifications",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView.builder(
        itemCount: 10, // Placeholder count
        itemBuilder: (context, index) {
          return ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.grey[900],
              child: const Icon(Icons.person, color: Colors.white),
            ),
            title: Text(
              "User $index liked your post",
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
            subtitle: const Text(
              "2 hours ago",
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            trailing: Container(
              width: 40,
              height: 40,
              color: Colors.grey[900],
              child: const Icon(Icons.image, color: Colors.grey, size: 20),
            ),
          );
        },
      ),
    );
  }
}