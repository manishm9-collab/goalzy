import 'package:flutter/material.dart';

class MessageScreen extends StatefulWidget {
  const MessageScreen({super.key});

  @override
  State<MessageScreen> createState() => _MessageScreenState();
}

class _MessageScreenState extends State<MessageScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      // 🔹 App Bar
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("John Doe", style: TextStyle(fontSize: 16)),
            Text("online",
                style: TextStyle(fontSize: 12, color: Colors.green)),
          ],
        ),
        actions: const [
          Icon(Icons.videocam),
          SizedBox(width: 16),
          Icon(Icons.call),
          SizedBox(width: 16),
        ],
      ),

      // 🔹 Messages + Input
      body: Column(
        children: [
          // 📨 Messages
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: 10,
              itemBuilder: (context, index) {
                return Align(
                  alignment: index.isEven
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: index.isEven
                          ? Colors.green[700]
                          : Colors.grey[800],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      "Hello 👋",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                );
              },
            ),
          ),

          // ⌨️ Message Input Box
          _buildMessageBox(),
        ],
      ),
    );
  }

  // =========================
  // MESSAGE INPUT BOX
  // =========================
  Widget _buildMessageBox() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      color: Colors.black,
      child: Row(
        children: [
          // 😊 Emoji
          IconButton(
            icon: const Icon(Icons.emoji_emotions_outlined,
                color: Colors.grey),
            onPressed: () {},
          ),

          // 📎 Attachment
          IconButton(
            icon: const Icon(Icons.attach_file, color: Colors.grey),
            onPressed: _showAttachments,
          ),

          // ✏️ Text Field
          Expanded(
            child: TextField(
              controller: _controller,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "Message",
                hintStyle: const TextStyle(color: Colors.grey),
                filled: true,
                fillColor: Colors.grey[900],
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          const SizedBox(width: 8),

          // 🎤 Mic
          CircleAvatar(
            radius: 22,
            backgroundColor: Colors.green,
            child: IconButton(
              icon: const Icon(Icons.mic, color: Colors.black),
              onPressed: () {},
            ),
          ),
        ],
      ),
    );
  }

  // =========================
  // ATTACHMENT BOTTOM SHEET
  // =========================
  void _showAttachments() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.black,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Wrap(
            spacing: 20,
            runSpacing: 20,
            children: [
              _attachmentItem(Icons.camera_alt, "Camera"),
              _attachmentItem(Icons.image, "Gallery"),
              _attachmentItem(Icons.insert_drive_file, "Document"),
              _attachmentItem(Icons.location_on, "Location"),
              _attachmentItem(Icons.contacts, "Contact"),
              _attachmentItem(Icons.audiotrack, "Audio"),
              _attachmentItem(Icons.poll, "Poll"),
              _attachmentItem(Icons.payment, "Payment"),
              _attachmentItem(Icons.event, "Event"),
              _attachmentItem(Icons.auto_awesome, "AI Image"),
            ],
          ),
        );
      },
    );
  }

  Widget _attachmentItem(IconData icon, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: 26,
          backgroundColor: Colors.grey[800],
          child: Icon(icon, color: Colors.green),
        ),
        const SizedBox(height: 6),
        Text(label,
            style: const TextStyle(color: Colors.white, fontSize: 12)),
      ],
    );
  }
}
