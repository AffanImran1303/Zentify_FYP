// lib/main.dart
import 'package:flutter/material.dart';
import 'core/splash_screen.dart'; // Import your new splash screen

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Zentify App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      // The splash screen is the first thing the user sees
      home: const SplashScreen(), 
    );
  }
}
