import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/detail_screen.dart';
import 'data/sample_data.dart';

void main() {
  runApp(const MovieApp());
}

class MovieApp extends StatelessWidget {
  const MovieApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Movie App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.grey.shade100,
      ),

      // Named routes — đáp ứng yêu cầu kỹ thuật
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        // Named route cho detail, nhận argument là Movie id
        '/detail': (context) {
          final id = ModalRoute.of(context)!.settings.arguments as String;
          final movie = sampleMovies.firstWhere((m) => m.id == id);
          return DetailScreen(movie: movie);
        },
      },
    );
  }
}
