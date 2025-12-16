// lib/user_home_screen.dart
import 'package:flutter/material.dart';
// Import services for app exit (needs external package if running on platform)
import 'dart:io'; 
import 'package:flutter/services.dart'; // For platform-specific actions

// Assuming these exist in the project structure
import 'package:zentify/user/QR_Scanner_screen.dart'; 
import 'package:zentify/user/map_screen.dart';
import 'package:zentify/user/popular_screen.dart';
import 'package:zentify/auth/role_selection_screen.dart';
import 'featured_screen.dart';

// --- NEW/UPDATED IMPORTS/CONSTANTS ---
// Placeholder paths
const String _kZentifyLogoPath = 'assets/images/zentify_logo.png'; // Placeholder logo asset
const String _kMapImagePath = 'assets/images/google_map.jpg'; 

// Color Definitions (Reusing from previous steps and matching the new design)
const Color _kPrimaryColor = Color(0xFF00C79A);

// --- 1. Placeholder Screens/Components for Navigation Targets ---
// You will need to create these files separately.
class AboutAppScreen extends StatelessWidget {
  const AboutAppScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About Zentify')),
      body: const Center(child: Text('Information about the Zentify application.')),
    );
  }
}

// Function to handle app exit with a confirmation dialog
Future<bool> _confirmExit(BuildContext context) async {
  return await showDialog<bool>(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text('Exit Application'),
        content: const Text('Are you sure you want to exit Zentify?'),
        actions: <Widget>[
          TextButton(
            child: const Text('Cancel'),
            onPressed: () => Navigator.of(context).pop(false),
          ),
          TextButton(
            child: const Text('Exit', style: TextStyle(color: Colors.red)),
            onPressed: () {
              Navigator.of(context).pop(true);
              // Exit logic: works differently based on the platform.
              if (Platform.isAndroid) {
                SystemNavigator.pop();
              } else if (Platform.isIOS) {
                exit(0);
              }
              // Note: For most debugging/web environments, SystemNavigator.pop() 
              // is preferred or you can just close the dialog.
            },
          ),
        ],
      );
    },
  ) ?? false;
}

// Function to handle app exit with a confirmation dialog
Future<bool> _confirmChangeRole(BuildContext context) async {
  return await showDialog<bool>(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text('Change My Role'),
        content: const Text('Are you sure you want to change your role?'),
        actions: <Widget>[
          TextButton(
            child: const Text('Cancel'),
            onPressed: () => Navigator.of(context).pop(false),
          ),
TextButton(
  // Changed button text to be clearer for navigation
  child: const Text('Yes', style: TextStyle(color: _kPrimaryColor)),
  onPressed: () {
    // 1. Close the AlertDialog
    Navigator.of(context).pop(); 
    
    // 2. Navigate to the RoleSelectionScreen
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const RoleSelectionScreen(),
      ),
    );
  },
),
        ],
      );
    },
  ) ?? false;
}

class UserHomeScreen extends StatelessWidget {
  const UserHomeScreen({super.key});

  // Reusable Widget for Category Headers (Featured, Popular) - Unchanged
  Widget _buildCategoryHeader(
      BuildContext context, 
      String title, 
      String subtitle, 
      VoidCallback onTapViewAll) { 
    // ... (implementation unchanged)
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: GestureDetector(
        onTap: onTapViewAll,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const Icon(Icons.arrow_forward, color: Colors.black54, size: 24),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // --- 2. UPDATED _buildDrawerItem (Removed unnecessary context parameter) ---
  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? iconColor,
  }) {
    return ListTile(
      leading: Icon(icon, color: iconColor ?? Colors.grey[700]),
      title: Text(title),
      onTap: onTap,
    );
  }

  // --- 3. UPDATED _buildAppDrawer ---
  Widget _buildAppDrawer(BuildContext context) { 
    return Drawer(
      backgroundColor: Colors.white,
      child: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          // --- Drawer Header with Logo (New) ---
          DrawerHeader(
            padding: const EdgeInsets.all(16.0),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // Replace this Text with a Logo Image
                Image.asset(
                  _kZentifyLogoPath, // Use your logo asset path
                  height: 30,
                  alignment: Alignment.centerLeft,
                ),
              ],
            ),
          ),
          
          // --- Custom User Links (Kept for completeness) ---
          _buildDrawerItem(
            icon: Icons.person_outline,
            title: 'My Profile',
            onTap: () {
              Navigator.pop(context);
              debugPrint('Navigate to Profile');
            },
          ),
          _buildDrawerItem(
            icon: Icons.verified_user_outlined,
            title: 'Halal Verification History',
            onTap: () {
              Navigator.pop(context);
              debugPrint('Navigate to History');
            },
          ),
          _buildDrawerItem(
            icon: Icons.settings_outlined,
            title: 'Settings',
            onTap: () {
              Navigator.pop(context);
              debugPrint('Navigate to Settings');
            },
          ),
          
          const Divider(),
          
          // --- NEW: About App Link ---
          _buildDrawerItem(
            icon: Icons.info_outline,
            title: 'About App',
            onTap: () {
              Navigator.pop(context); // Close the drawer
              Navigator.push(
                context, 
                MaterialPageRoute(builder: (context) => const AboutAppScreen()),
              );
            },
          ),

          // --- NEW: Change Role Link ---
          _buildDrawerItem(
            icon: Icons.switch_account_outlined,
            title: 'Change Role',
            onTap: () {
              Navigator.pop(context); // Close the drawer
              _confirmChangeRole(context);
            },
          ),
          
          const Divider(),

          // --- NEW: Exit Link with Confirmation ---
          _buildDrawerItem(
            icon: Icons.exit_to_app,
            title: 'Exit',
            iconColor: Colors.red,
            onTap: () {
              Navigator.pop(context); // Close the drawer immediately
              _confirmExit(context);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      endDrawer: _buildAppDrawer(context), // Use the new drawer implementation
      // FloatingActionButton - Unchanged
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const QrScannerScreen(),
            ),
          );
        },
        backgroundColor: _kPrimaryColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30.0),
        ),
        label: const Row(
          children: <Widget>[
            Icon(Icons.qr_code_scanner, color: Colors.white, size: 24),
            SizedBox(width: 8),
            Text(
              'Scan QR',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(top: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // --- A. Header/Search Row --- (Unchanged)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Container(
                        height: 50,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: Colors.grey[100], // Use a light background color
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Row(
                          children: <Widget>[
                            Icon(Icons.location_on, color: _kPrimaryColor),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'xyz street, king valley',
                                style: TextStyle(color: Colors.black87),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Builder(
                      builder: (context) {
                        return IconButton(
                          icon: const Icon(Icons.menu, color: Colors.black87, size: 30),
                          onPressed: () {
                            Scaffold.of(context).openEndDrawer();
                          },
                        );
                      }
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // --- B. Main Title --- (Unchanged)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.0),
                child: Text(
                  'Find Verified Halal\nMeat Near You',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // --- C. Map Preview Placeholder --- (Unchanged from previous step)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const MapScreen(),
                      ),
                    );
                  },
                  child: Container(
                    height: 120,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _kPrimaryColor.withOpacity(0.5), 
                        width: 1.0
                      ),
                      image: const DecorationImage(
                        image: AssetImage(_kMapImagePath), 
                        fit: BoxFit.cover,
                        alignment: Alignment.center,
                      ),
                    ),
                    child: Stack(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: Colors.black.withOpacity(0.40), 
                          ),
                        ),
                        const Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              Icon(Icons.map_outlined, color: Colors.white), 
                              SizedBox(width: 8),
                              Text(
                                'View Map',
                                style: TextStyle(
                                  color: Colors.white, 
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // --- D. Featured Section --- (Unchanged)
              _buildCategoryHeader(
                context, 
                'Featured', 
                'Top Halal Pick For You',
                () {
                  Navigator.push(
                    context, 
                    MaterialPageRoute(
                      builder: (context) => const FeaturedStoresScreen(), 
                    ),
                  );
                },
              ),

              const SizedBox(height: 16),

              // Horizontal Scrollable List for Featured (Unchanged)
              SizedBox(
                height: 160,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  children: const <Widget>[
                    _StoreCard(
                      title: 'Al-Noor Meats',
                      subtitle: 'Greenwood',
                      rating: '4.9',
                      backgroundImagePath: 'assets/images/al_noor_meats.jpg',
                    ),
                    _StoreCard(
                      title: 'PureHalal Butchery',
                      subtitle: 'Oakwood',
                      rating: '4.8',
                      backgroundImagePath: 'assets/images/purehalal_butcher.jpg',
                    ),
                    _StoreCard(
                      title: 'MeatHub Express',
                      subtitle: 'Downtown',
                      rating: '4.7',
                      backgroundImagePath: 'assets/images/meathub_express.jpg',
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // --- E. Popular Section --- (Unchanged)
              _buildCategoryHeader(
                context, 
                'Popular', 
                'Nearby Halal Favorites',
                () {
                  Navigator.push(
                    context, 
                    MaterialPageRoute(
                      builder: (context) => const PopularStoresScreen(),
                    ),
                  );
                },
              ),

              const SizedBox(height: 16),

              // Horizontal Scrollable List for Popular (Unchanged)
              SizedBox(
                height: 160,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  children: const <Widget>[
                    _StoreCard(
                      title: 'PureHalal Butchery',
                      subtitle: 'Oakwood',
                      rating: '4.8',
                      backgroundImagePath: 'assets/images/purehalal_butcher.jpg',
                    ),
                    _StoreCard(
                      title: 'MeatHub Express',
                      subtitle: 'Downtown',
                      rating: '4.7',
                      backgroundImagePath: 'assets/images/meathub_express.jpg',
                    ),
                    _StoreCard(
                      title: 'Al-Noor Meats',
                      subtitle: 'Greenwood',
                      rating: '4.9',
                      backgroundImagePath: 'assets/images/al_noor_meats.jpg',
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }
}

// Reusable Widget for the store/butchery cards - Unchanged
class _StoreCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String rating;
  final String backgroundImagePath; 

  const _StoreCard({
    required this.title,
    required this.subtitle,
    required this.rating,
    required this.backgroundImagePath,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 150,
      margin: const EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        // color: _kCardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _kPrimaryColor.withOpacity(0.5),
          width: 1.5,
        ),
        image: DecorationImage(
          image: AssetImage(backgroundImagePath),
          fit: BoxFit.cover,
        ),
      ),
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10.5),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.0),
                  Colors.black.withOpacity(0.4),
                  Colors.black.withOpacity(0.7),
                ],
                stops: const [0.0, 0.6, 1.0],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: <Widget>[
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        const Icon(Icons.star, color: Colors.amber, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          rating,
                          style: const TextStyle(fontSize: 12, color: Colors.white),
                        ),
                      ],
                    ),
                    const Icon(Icons.chevron_right, color: Colors.white, size: 20),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}