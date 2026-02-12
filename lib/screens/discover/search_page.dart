import 'package:flutter/material.dart';

class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  static final List<Map<String, String>> recentUsers = [
    {'name': 'storytv.official', 'subtitle': 'Story TV'},
    {'name': 'kajalpandeyreal', 'subtitle': 'Kajal Pandey'},
    {'name': 'legend', 'subtitle': '1.2M followers'},
    {'name': 'maisamayhoon', 'subtitle': '7.4M followers'},
    {'name': 'ggv_confession', 'subtitle': 'GGV CONFESSION'},
    {'name': 'tashi.yt', 'subtitle': 'Tashi Lama'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: BackButton(color: Colors.black),
        title: TextField(
          decoration: InputDecoration(
            hintText: 'Search',
            filled: true,
            fillColor: Colors.grey.shade200,
            prefixIcon: const Icon(Icons.search),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ),

      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Recent',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),

          Expanded(
            child: ListView.builder(
              itemCount: recentUsers.length,
              itemBuilder: (context, index) {
                final user = recentUsers[index];

                return ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.grey,
                    child: Icon(Icons.person, color: Colors.white),
                  ),
                  title: Text(user['name']!),
                  subtitle: Text(user['subtitle']!),
                  trailing: IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {},
                  ),
                  onTap: () {
                    // TODO: open profile
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
