import 'package:flutter/material.dart';
import 'screens/login_screen.dart';

/// Lab 10.1 - Mock Login
/// Demonstrates:
/// - Login UI with form validation
/// - Mock backend authentication with delay
/// - Navigation on successful login
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lab 10.1 - Mock Login',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.grey[50],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
      home: const LoginScreen(),
      routes: {
        '/': (context) => const LoginScreen(),
      },
    );
  }
}
