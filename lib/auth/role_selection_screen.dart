// lib/role_selection_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Import this to use SystemNavigator.pop()

import '../user/home_screen.dart'; // Import the User screen
import '../admin/login_screen.dart'; // Import the Admin screen

// Color Definitions based on the provided design
const Color _kBackgroundColor = Color(0xFFF7FFF9);
const Color _kPrimaryColor = Color(0xFF00C79A);
const Color _kCardBackground = Color(0xFFE6F8F3);

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  // --- NEW: Method to show the exit confirmation dialog ---
  Future<void> _showExitConfirmation(BuildContext context) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // User must tap a button
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: const Text('Confirm Exit'),
          content: const SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text('Are you sure you want to exit the app?'),
              ],
            ),
          ),
          actions: <Widget>[
            // --- No Button (Dismiss Dialog) ---
            TextButton(
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.grey),
              ),
              onPressed: () {
                // Dismisses the dialog
                Navigator.of(context).pop(); 
              },
            ),
            
            // --- Yes Button (Exit App) ---
            TextButton(
              child: const Text(
                'Yes, Exit',
                style: TextStyle(color: _kPrimaryColor, fontWeight: FontWeight.bold),
              ),
              onPressed: () {
                // Terminate the app using platform services
                SystemNavigator.pop(); 
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // Use white or the light background
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // --- 1. Header Row (Title and Exit Button) ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  const Text(
                    'Select Your Role',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  
                  // --- UPDATED: Exit Button ---
                  TextButton(
                    onPressed: () {
                      _showExitConfirmation(context); // Call the new confirmation method
                    },
                    child: const Text(
                      'Exit',
                      style: TextStyle(color: Colors.black),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 48), // Spacer after the title

              // --- 2. Role Selection Cards ---
              _RoleSelectionCard(
                title: 'I am a User',
                description: 'Explore and verify halal products',
                onTap: () {
                  // Assuming UserHomeScreen is imported/defined elsewhere
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const UserHomeScreen()),
                  );
                },
              ),
              
              const SizedBox(height: 20), // Space between cards

              _RoleSelectionCard(
                title: 'I am an Admin',
                description: 'Manage, add and track halal batches',
                onTap: () {
                  // Assuming GoogleSignInScreen is imported/defined elsewhere
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const GoogleSignInScreen()),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- Reusable Widget for the Role Card (Unchanged) ---
class _RoleSelectionCard extends StatelessWidget {
  final String title;
  final String description;
  final VoidCallback onTap;

  const _RoleSelectionCard({
    required this.title,
    required this.description,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12), // Match the card corner radius
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20.0),
        decoration: BoxDecoration(
          color: _kCardBackground, // Lightest color for the card background
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _kPrimaryColor, // Bright teal color for the border
            width: 2.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              description,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[700],
              ),
            ),
          ],
        ),
      ),
    );
  }
}