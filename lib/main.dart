import 'package:flutter/material.dart';

void main() {
  runApp(const SliceCoApp());
}

/// Root of the Slice & Co. pizza ordering app.
/// Defines the app-wide theme (pizza-red, basil-green, cream) used everywhere.
class SliceCoApp extends StatelessWidget {
  const SliceCoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Slice & Co.',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFFFF8F0), // cream
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFC62828),
          primary: const Color(0xFFC62828),   // pizza red
          secondary: const Color(0xFF43A047), // basil green
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFC62828),
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFC62828),
            foregroundColor: Colors.white,
          ),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

/// Temporary landing screen for the base/theme commit.
/// The menu and order-planning features are added in later commits.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('🍕 Slice & Co.')),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('🍕', style: TextStyle(fontSize: 72)),
            SizedBox(height: 12),
            Text('Slice & Co. Pizza',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            SizedBox(height: 6),
            Text('Order planning on a budget'),
          ],
        ),
      ),
    );
  }
}