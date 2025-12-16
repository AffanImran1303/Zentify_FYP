// lib/google_sign_in_screen.dart
import 'package:flutter/material.dart';
import 'package:zentify/admin/home_screen.dart';
import 'package:zentify/admin/slaughterhouse_screen.dart';

// Color Definitions (Reusing the primary color from previous steps)
const Color _kPrimaryColor = Color(0xFF00C79A); 

class GoogleSignInScreen extends StatelessWidget {
  const GoogleSignInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // --- 1. Back Button ---
              IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.black, size: 30),
                onPressed: () {
                  Navigator.pop(context); // Navigates back to the previous screen (Role Selection)
                },
              ),
              
              const SizedBox(height: 32),

              // --- 2. Illustration Placeholder ---
              Center(
                child: Image.asset(
                  // NOTE: Replace this with your actual image asset path for the illustration.
                  // For now, we use a placeholder that will generate a dummy image.
                  'assets/images/signUp&login.png', 
                  height: 250, 
                  errorBuilder: (context, error, stackTrace) {
                    // Fallback visual if the asset is missing
                    return Container(
                      height: 250,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Center(
                        child: Text(
                          'Illustration Placeholder', 
                          style: TextStyle(color: Colors.black54),
                        ),
                      ),
                    );
                  },
                ),
              ),
              
              const SizedBox(height: 48),

              // --- 3. Main Title ---
              const Text(
                'Get Started with\nGoogle',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              
              const SizedBox(height: 12),

              // --- 4. Subtitle/Description ---
              Text(
                'Use your Google account to quickly log in and start\nmanaging halal batches',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                  height: 1.4,
                ),
              ),
              
              const Spacer(), // Pushes the button to the bottom

              // --- 5. "Start with my Google Account" Button ---
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () {
                    
                    debugPrint('Google Sign In Process Initiated');
Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const MySlaughterHouseScreen(),
        ),
      );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _kPrimaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Start with my Google Account',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20), // Bottom padding for the button
            ],
          ),
        ),
      ),
    );
  }
}