import 'package:flutter/material.dart';
import 'screens/lab1_assets_screen.dart';
import 'screens/lab2_local_storage_screen.dart';
import 'screens/lab3_crud_screen.dart';

void main() {
  runApp(const Lab9App());
}

/// Root app – Lab 9: JSON & Local Storage
class Lab9App extends StatelessWidget {
  const Lab9App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lab 9 – JSON Storage',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const Lab9HomeScreen(),
    );
  }
}

/// Home screen với menu 3 labs
class Lab9HomeScreen extends StatelessWidget {
  const Lab9HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final labs = [
      {
        'title': 'Lab 9.1 – Read JSON From Assets',
        'desc': 'Load embedded JSON file using rootBundle',
        'icon': Icons.folder_open,
        'color': Colors.indigo,
        'screen': const Lab1AssetsScreen(),
      },
      {
        'title': 'Lab 9.2 – Local Storage Save & Load',
        'desc': 'Persist data to device storage using path_provider',
        'icon': Icons.save_alt,
        'color': Colors.teal,
        'screen': const Lab2LocalStorageScreen(),
      },
      {
        'title': 'Lab 9.3 – CRUD + Search Mini Database',
        'desc': 'Full CRUD operations with auto-save & search',
        'icon': Icons.edit_note,
        'color': Colors.deepPurple,
        'screen': const Lab3CRUDScreen(),
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lab 9 – JSON & Local Storage'),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: labs.length,
        itemBuilder: (context, index) {
          final lab = labs[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            elevation: 2,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => lab['screen'] as Widget),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: (lab['color'] as Color).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(lab['icon'] as IconData,
                          color: lab['color'] as Color, size: 28),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            lab['title'] as String,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            lab['desc'] as String,
                            style: const TextStyle(
                                fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios,
                        size: 16, color: Colors.grey),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
