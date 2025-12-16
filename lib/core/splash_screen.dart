// lib/splash_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
// Import your main app screen here (we'll assume it's called HomeScreen)
import '../auth/role_selection_screen.dart'; 

// Define a custom color based on the image (a light greenish/teal background)
const Color _kBackgroundColor = Color(0xFFF7FFF9);
// Define the primary color for the logo and indicator (a bright teal/green)
const Color _kPrimaryColor = Color(0xFF00C79A); 
// We are defining the colors here to keep the main widget clean.

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Start a timer to simulate loading and navigate after 3 seconds
    Timer(
      const Duration(seconds: 5),
      () => Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const RoleSelectionScreen()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Determine the height of the screen for positioning
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      // Set the background color to match the light, soft tone in the image
      backgroundColor: _kBackgroundColor,
      body: Center(
        child: Column(
          // Use MainAxisAlignment.center to center content vertically
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            // --- 1. The Logo and Text ---
            Image.asset(
              'assets/images/zentify_logo.png', // Replace with your logo path
              height: 50, // Adjust size as needed
            ),
            
            // --- A Spacer to push the indicator down ---
            SizedBox(height: screenHeight * 0.3), 

            // --- 2. The Loading Indicator ---
            SizedBox(
              width: 30,
              height: 30,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                // Set the indicator color to match the logo's bright color
                valueColor: const AlwaysStoppedAnimation<Color>(_kPrimaryColor),
                backgroundColor: _kPrimaryColor.withOpacity(0.2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}