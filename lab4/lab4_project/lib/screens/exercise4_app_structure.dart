import 'package:flutter/material.dart';

class Exercise4AppStructure extends StatelessWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onThemeToggle;

  const Exercise4AppStructure({
    super.key,
    required this.isDarkMode,
    required this.onThemeToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Exercise 4 – App Str...'),
        actions: [
          Row(
            children: [
              const Text('Dark'),
              Switch(value: isDarkMode, onChanged: onThemeToggle),
              const SizedBox(width: 8),
            ],
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isDarkMode ? Icons.dark_mode : Icons.light_mode,
                size: 80,
                color: isDarkMode ? Colors.amber : Colors.orange,
              ),
              const SizedBox(height: 24),
              Text(
                isDarkMode ? 'Dark Mode is ON' : 'Light Mode is ON',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              const Text(
                'This is a simple screen with theme toggle.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    children: [
                      const ListTile(
                        leading: Icon(Icons.palette),
                        title: Text('Primary Color'),
                        subtitle: Text('Deep Purple'),
                      ),
                      ListTile(
                        leading: const Icon(Icons.brightness_6),
                        title: const Text('Current Mode'),
                        subtitle: Text(isDarkMode ? 'Dark' : 'Light'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => onThemeToggle(!isDarkMode),
        tooltip: 'Toggle Theme',
        child: Icon(isDarkMode ? Icons.light_mode : Icons.dark_mode),
      ),
    );
  }
}
