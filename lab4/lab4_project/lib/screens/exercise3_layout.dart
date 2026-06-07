import 'package:flutter/material.dart';

class Exercise3Layout extends StatelessWidget {
  const Exercise3Layout({super.key});

  static const List<Map<String, String>> movies = [
    {'title': 'Avatar', 'description': 'Sample description'},
    {'title': 'Inception', 'description': 'Sample description'},
    {'title': 'Interstellar', 'description': 'Sample description'},
    {'title': 'Joker', 'description': 'Sample description'},
    {'title': 'The Dark Knight', 'description': 'Sample description'},
    {'title': 'Avengers', 'description': 'Sample description'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Exercise 3 – Layout Demo')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tiêu đề section với Padding
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Text('Now Playing',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          ),

          // Row thống kê
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _statCard('6', 'Movies'),
                _statCard('2026', 'Year'),
                _statCard('HD', 'Quality'),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // ListView.builder chiếm phần còn lại
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: movies.length,
              itemBuilder: (context, index) {
                final m = movies[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.blue.shade100,
                        child: Text(m['title']![0],
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(m['title']!,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600, fontSize: 16)),
                          const SizedBox(height: 4),
                          Text(m['description']!,
                              style: const TextStyle(color: Colors.grey, fontSize: 13)),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(String value, String label) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}
