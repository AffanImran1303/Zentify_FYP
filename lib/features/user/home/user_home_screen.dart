import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:zentify/core/constants/app_colors.dart';
import 'package:zentify/core/constants/app_sizes.dart';
import 'package:zentify/core/routes/app_routes.dart';
import 'package:zentify/data/models/verified_stores.dart';

class UserHomeScreen extends StatefulWidget {
  const UserHomeScreen({super.key});

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  String _currentAddress = "Locating...";
  final String _stadiamapsApiKey = "4228b154-7511-4d23-b4e9-82d568339f3a";

  @override
  void initState() {
    super.initState();
    _determinePosition();
  }

  // --- Location Logic ---
  Future<void> _determinePosition() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) setState(() => _currentAddress = "Enable GPS");
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (mounted) setState(() => _currentAddress = "Permission Denied");
          return;
        }
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.low 
      );
      
      await _getAddressFromLatLng(position.latitude, position.longitude);
    } catch (e) {
      if (mounted) setState(() => _currentAddress = "NYC, USA");
    }
  }

  Future<void> _getAddressFromLatLng(double lat, double lng) async {
    final url = Uri.parse(
        'https://api.stadiamaps.com/geocoding/v1/reverse?point.lat=$lat&point.lon=$lng&api_key=$_stadiamapsApiKey');
    
    try {
      final response = await http.get(url).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['features'] != null && data['features'].isNotEmpty) {
          final props = data['features'][0]['properties'];
          String area = props['neighbourhood'] ?? props['locality'] ?? props['label'] ?? "Current Location";
          String city = props['region_a'] ?? props['county'] ?? "";
          if (mounted) {
            setState(() => _currentAddress = city.isNotEmpty ? "$area, $city" : area);
          }
        }
      }
    } catch (_) {
      if (mounted) setState(() => _currentAddress = "NYC, USA");
    }
  }

  Stream<List<VerifiedStore>> _getAllStores() {
    return FirebaseFirestore.instance
        .collection('verified_stores')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => VerifiedStore.fromMap(doc.data(), doc.id))
            .toList());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      endDrawer: _buildDrawer(context), // Your existing side drawer
      floatingActionButton: _buildScanButton(context),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildGrabHeader(context),
            const SizedBox(height: 50), // Gap for the overlapping bar
            
            _CategoryHeader(
              title: 'Featured Stores',
              subtitle: 'Top Halal Picks For You',
              onTap: () => Navigator.pushNamed(context, AppRoutes.featuredStores),
            ),
            _buildStoreList(),

            const SizedBox(height: AppSizes.p32),

            _CategoryHeader(
              title: 'Popular Stores',
              subtitle: 'Nearby Halal Favorites',
              onTap: () => Navigator.pushNamed(context, AppRoutes.popularStores),
            ),
            _buildStoreList(),
            
            const SizedBox(height: 120), 
          ],
        ),
      ),
    );
  }

  Widget _buildGrabHeader(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          height: 230,
          padding: const EdgeInsets.fromLTRB(24, 60, 24, 20),
          decoration: const BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(32),
              bottomRight: Radius.circular(32),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Find Verified Halal\nMeat Near You",
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textPrimary,
                      height: 1.1,
                    ),
                  ),
                  Builder(builder: (context) => IconButton(
                    icon: const Icon(Icons.menu_rounded, color: Colors.black, size: 32),
                    onPressed: () => Scaffold.of(context).openEndDrawer(),
                  )),
                ],
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: () {}, // Future deals logic
                child: const Row(
                  children: [
                    Text(
                      "Exclusively with Zentify",
                      style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    SizedBox(width: 4),
                    Icon(Icons.arrow_forward_ios_rounded, size: 12, color: Colors.black54),
                  ],
                ),
              ),
            ],
          ),
        ),
        
        // Overlapping Location Bar
        Positioned(
          bottom: -28,
          left: 24,
          right: 24,
          child: GestureDetector(
            onTap: () => Navigator.pushNamed(context, AppRoutes.mapScreen),
            child: Container(
              height: 56,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  )
                ],
                border: Border.all(color: Colors.grey.shade100),
              ),
              child: Row(
                children: [
                  const Icon(Icons.location_on_rounded, color: AppColors.primary, size: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _currentAddress,
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Icon(Icons.arrow_drop_down_rounded, color: Colors.grey.shade400),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStoreList() {
    return SizedBox(
      height: 220, // Increased height for cleaner cards
      child: StreamBuilder<List<VerifiedStore>>(
        stream: _getAllStores(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final stores = snapshot.data ?? [];
          return ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            itemCount: stores.length,
            itemBuilder: (context, index) => _ModernStoreCard(store: stores[index]),
          );
        },
      ),
    );
  }

  Widget _buildScanButton(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: () => Navigator.pushNamed(context, AppRoutes.qrScanner),
      backgroundColor: AppColors.primary, // Dark contrast for the mint UI
      elevation: 6,
      label: const Text('Scan QR', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
      icon: const Icon(Icons.qr_code_scanner_rounded, color:AppColors.textPrimary),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          DrawerHeader(child: Center(child: Image.asset('assets/images/zentify_logo.png', height: 40))),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('My Profile'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.switch_account_outlined),
            title: const Text('Change Role'),
            onTap: () {
              Navigator.pop(context);
              _handleChangeRole(context);
            },
          ),
          const Spacer(),
          ListTile(
            leading: const Icon(Icons.exit_to_app, color: AppColors.error),
            title: const Text('Exit', style: TextStyle(color: AppColors.error)),
            onTap: () {
              Navigator.pop(context);
              _handleExit(context);
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // --- Auth/Exit Dialogs ---
  void _handleExit(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Exit Zentify'),
        content: const Text('Are you sure you want to exit?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Platform.isAndroid ? SystemNavigator.pop() : exit(0),
            child: const Text('Exit', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }

  void _handleChangeRole(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Change Role'),
        content: const Text('Switch back to role selection?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pushNamedAndRemoveUntil(
                context, AppRoutes.roleSelection, (route) => false),
            child: const Text('Yes', style: TextStyle(color: AppColors.primary)),
          ),
        ],
      ),
    );
  }
}

// Modernized Store Card
class _ModernStoreCard extends StatelessWidget {
  final VerifiedStore store;
  const _ModernStoreCard({required this.store});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: 170,
      margin: const EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      // 1. Use ClipRRect to ensure the ripple effect follows the card corners
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Material(
          color: Colors.transparent, // Keeps our container background
          child: InkWell(
            // 2. Navigation logic goes here
            onTap: () {
              Navigator.pushNamed(
                context, 
                AppRoutes.storeDetails,// Ensure this exists in your app_routes.dart
                arguments: store,       // Passing the store object to the detail page
              );
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                  child: Image.network(
                    store.imageUrl,
                    height: 100,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        Container(color: Colors.grey.shade200, height: 100),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        store.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleLarge?.copyWith(fontSize: 15),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.star_rounded, color: Colors.amber, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            store.rating.toString(),
                            style: textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            "Verified",
                            style: textTheme.labelLarge?.copyWith(
                                fontSize: 10, color: const Color(0xFF15F5BA)),
                          ),
                        ],
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryHeader extends StatelessWidget {
  final String title, subtitle;
  final VoidCallback onTap;
  const _CategoryHeader({required this.title, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: -0.5)),
              Text(subtitle, style: TextStyle(color: Colors.grey.shade500, fontSize: 13, fontWeight: FontWeight.w500)),
            ],
          ),
          TextButton(
            onPressed: onTap,
            child: const Text("See All", style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}