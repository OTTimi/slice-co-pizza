import 'package:flutter/material.dart';
import 'menu_screen.dart';

void main() {
  runApp(const SliceCoApp());
}

/// Root of the Slice & Co. app (theme + home screen).
class SliceCoApp extends StatelessWidget {
  const SliceCoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Slice & Co.',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFFFF8F0),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFC62828),
          primary: const Color(0xFFC62828),
          secondary: const Color(0xFF43A047),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFC62828),
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
      ),
      home: const MenuScreen(),
    );
  }
}