// lib/admin_home_screen.dart
import 'package:flutter/material.dart';
import 'package:zentify/admin/profile_screen.dart';
import 'package:zentify/auth/role_selection_screen.dart';
import 'package:zentify/admin/entries/add_new_entry_screen.dart';
import 'package:zentify/admin/entries/view_all_entries_screen.dart'; // <--- NEW IMPORT

// Color Definitions (Reusing the primary color from previous steps)
const Color _kPrimaryColor = Color(0xFF00C79A); 
const Color _kCardBackground = Color(0xFFE6F8F3); 
const Color _kLightBackgroundColor = Color(0xFFF7FFF9); // For consistency

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key, required String slaughterHouseName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      
      // --- 1. Bottom Navigation Bar (Unchanged) ---
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.white,
        selectedItemColor: _kPrimaryColor,
        unselectedItemColor: Colors.grey,
        currentIndex: 0, // Assuming Home is the first tab
        showSelectedLabels: true,
        showUnselectedLabels: false,
        type: BottomNavigationBarType.fixed, // To show all items clearly
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
onTap: (index) {
          if (index == 1) { // Index 1 corresponds to the 'Profile' tab
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const AdminProfileScreen(),
              ),
            );
          }
        },
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // ... (Header and Recent Entries sections are unchanged) ...
              
              // --- 2. Header (Greeting and Exit Button) ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hey Sheikh Ali!',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Welcome to Zentify',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                  TextButton(
                    onPressed: () {
                      // Note: Assuming you've implemented the confirmation dialog 
                      // as discussed in the previous turn. This uses a simple navigation 
                      // back to the Role Selection screen for placeholder purposes.
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const RoleSelectionScreen(),
                        ),
                      );
                      debugPrint('Exit button pressed');
                    },
                    child: const Text(
                      'Exit',
                      style: TextStyle(color: Colors.black),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 40),

              // --- 3. Recent Entries Header ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  const Text(
                    'Recent Entries',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  TextButton(
onPressed: () {
                          // <--- NEW NAVIGATION LOGIC HERE --->
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const AllRecentEntriesScreen(),
                            ),
                          );
                        },
                    child: const Text(
                      'View All',
                      style: TextStyle(color: Colors.black54),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),

              // --- 4. Recent Entries Horizontal List ---
              SizedBox(
                height: 100, // Fixed height for the cards
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: const <Widget>[
                    _RecentEntryCard(
                      batch: '#2025-089',
                      product: 'Lamb/Shoulder',
                      units: '79 Unit',
                      date: '08 Aug 2025, 11:00 UTC',
                    ),
                    _RecentEntryCard(
                      batch: '#2025-077',
                      product: 'Veal/Chest',
                      units: '60 Unit',
                      date: '03 Aug 2025, 08:00 UTC',
                    ),
                    _RecentEntryCard(
                      batch: '#2025-062',
                      product: 'Goat/Leg',
                      units: '55 Unit',
                      date: '28 Jul 2025, 10:30 UTC',
                    ),
                  ],
                ),
              ),

              // --- 5. Carousel Indicators (Small dots) ---
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (index) {
                  // Simple dot indicator, assuming 3 items
                  return Container(
                    width: 8.0,
                    height: 8.0,
                    margin: const EdgeInsets.symmetric(horizontal: 4.0),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: index == 0 ? _kPrimaryColor : Colors.grey[300],
                    ),
                  );
                }),
              ),
              
              const SizedBox(height: 40),

              // --- 6. New Entry Card (Large Floating Card) ---
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24.0),
                decoration: BoxDecoration(
                  color: _kCardBackground,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      spreadRadius: 2,
                      blurRadius: 5,
                      offset: const Offset(0, 3), 
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'New Entry',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        SizedBox(height: 8),
                        SizedBox(
                          width: 200, // Constrain width for description
                          child: Text(
                            'Enter details for a new meat batch to begin blockchain verification',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.black54,
                            ),
                          ),
                        ),
                      ],
                    ),
                    // Plus Icon Button (UPDATED)
                    Container(
                      decoration: BoxDecoration(
                        color: _kPrimaryColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.add, color: Colors.white, size: 30),
                        onPressed: () {
                          // <--- NEW NAVIGATION LOGIC HERE --->
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const AddNewEntryScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- Reusable Widget for Recent Entry Cards (Unchanged) ---
class _RecentEntryCard extends StatelessWidget {
  final String batch;
  final String product;
  final String units;
  final String date;

  const _RecentEntryCard({
    required this.batch,
    required this.product,
    required this.units,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 210, // Fixed width for horizontal scrolling
      margin: const EdgeInsets.only(right: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _kCardBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                'Batch $batch',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: Colors.black87,
                ),
              ),
              Text(
                units,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: _kPrimaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.inventory_2_outlined, size: 16, color: Colors.black54),
              const SizedBox(width: 4),
              Text(product, style: const TextStyle(fontSize: 12, color: Colors.black54)),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.calendar_today_outlined, size: 16, color: Colors.black54),
              const SizedBox(width: 4),
              Text(date, style: const TextStyle(fontSize: 12, color: Colors.black54)),
            ],
          ),
        ],
      ),
    );
  }
}