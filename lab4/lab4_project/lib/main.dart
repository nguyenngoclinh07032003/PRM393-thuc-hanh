import 'package:flutter/material.dart';
import 'screens/exercise1_core_widgets.dart';
import 'screens/exercise2_input_controls.dart';
import 'screens/exercise3_layout.dart';
import 'screens/exercise4_app_structure.dart';
import 'screens/exercise5_ui_fixes.dart';

void main() {
  runApp(const Lab4App());
}

class Lab4App extends StatefulWidget {
  const Lab4App({super.key});

  @override
  State<Lab4App> createState() => _Lab4AppState();
}

class _Lab4AppState extends State<Lab4App> {
  bool _isDarkMode = false;

  void toggleTheme(bool value) {
    setState(() => _isDarkMode = value);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lab 4 – Flutter UI Fundamentals',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: Lab4Home(isDarkMode: _isDarkMode, onThemeToggle: toggleTheme),
    );
  }
}

class Lab4Home extends StatelessWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onThemeToggle;

  const Lab4Home({
    super.key,
    required this.isDarkMode,
    required this.onThemeToggle,
  });

  @override
  Widget build(BuildContext context) {
    final exercises = [
      {
        'title': 'Exercise 1 – Core Widgets Demo',
        'subtitle': 'Text, Image, Icon, Card, ListTile',
        'icon': Icons.widgets,
        'color': Colors.blue,
        'screen': const Exercise1CoreWidgets(),
      },
      {
        'title': 'Exercise 2 – Input Controls Demo',
        'subtitle': 'Slider, Switch, RadioListTile, DatePicker',
        'icon': Icons.tune,
        'color': Colors.green,
        'screen': const Exercise2InputControls(),
      },
      {
        'title': 'Exercise 3 – Layout Demo',
        'subtitle': 'Column, Row, Padding, ListView',
        'icon': Icons.view_column,
        'color': Colors.orange,
        'screen': const Exercise3Layout(),
      },
      {
        'title': 'Exercise 4 – App Structure & Theme',
        'subtitle': 'Scaffold, AppBar, FAB, ThemeData',
        'icon': Icons.palette,
        'color': Colors.purple,
        'screen': Exercise4AppStructure(
          isDarkMode: isDarkMode,
          onThemeToggle: onThemeToggle,
        ),
      },
      {
        'title': 'Exercise 5 – Common UI Fixes',
        'subtitle': 'ListView, overflow, setState, DatePicker',
        'icon': Icons.build,
        'color': Colors.red,
        'screen': const Exercise5UIFixes(),
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lab 4 – Flutter UI Fundamentals'),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: exercises.length,
        itemBuilder: (context, index) {
          final ex = exercises[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: (ex['color'] as Color).withOpacity(0.15),
                child: Icon(ex['icon'] as IconData, color: ex['color'] as Color),
              ),
              title: Text(
                ex['title'] as String,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(ex['subtitle'] as String),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ex['screen'] as Widget),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
