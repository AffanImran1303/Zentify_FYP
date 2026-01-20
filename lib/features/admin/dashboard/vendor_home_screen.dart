// lib/features/admin/dashboard/vendor_home_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:web3dart/web3dart.dart';
import 'package:zentify/features/admin/profile/vendor_profile_screen.dart';
import 'package:zentify/features/admin/entries/add_new_entry_screen.dart';
import 'package:zentify/features/admin/entries/view_all_entries_screen.dart';
import 'package:zentify/providers/auth_provider.dart';
import 'package:zentify/data/blockchain/services.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  final BlockchainService _blockchainService = BlockchainService();
  late Future<List<Map<String, dynamic>>> _recentEntries;

  @override
  void initState() {
    super.initState();
    _recentEntries = _loadBlockchainData();
  }

  Future<List<Map<String, dynamic>>> _loadBlockchainData() async {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final String? privKey = authProvider.user?.privKey;
      if (privKey == null) return [];

      final credentials = EthPrivateKey.fromHex(privKey);
      final String publicAddress = credentials.address.hex;

      await _blockchainService.init();
      return await _blockchainService.getRecentBatches(publicAddress);
    } catch (e) {
      debugPrint("Blockchain Load Error: $e");
      return [];
    }
  }

  Future<void> _showExitDialog(BuildContext context, TextTheme textTheme) async {
    final bool? shouldExit = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text('Exit App', style: textTheme.titleLarge),
        content: Text('Are you sure you want to exit?', style: textTheme.bodyMedium),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('No', style: textTheme.labelLarge?.copyWith(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Yes', style: textTheme.labelLarge?.copyWith(color: AppColors.error)),
          ),
        ],
      ),
    );

    if (shouldExit == true) {
      if (Platform.isAndroid) {
        SystemNavigator.pop();
      } else {
        exit(0);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final authProvider = context.watch<AuthProvider>();
    final userName = authProvider.user?.userInfo?.name ?? 'Vendor';
    final houseName = authProvider.selectedSlaughterHouse;
    final certBody = authProvider.selectedCertificationBody;

    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.white,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        selectedLabelStyle: textTheme.labelSmall?.copyWith(fontWeight: FontWeight.bold),
        unselectedLabelStyle: textTheme.labelSmall,
        currentIndex: 0,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home_rounded), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
        onTap: (index) {
          if (index == 1) {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const AdminProfileScreen()));
          }
        },
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            setState(() {
              _recentEntries = _loadBlockchainData();
            });
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSizes.p24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // --- TOP BAR ---
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Image.asset('assets/images/zentify_logo.png', height: 24, fit: BoxFit.contain),
                    IconButton(
                      onPressed: () => _showExitDialog(context, textTheme),
                      icon: const Icon(Icons.power_settings_new_rounded, color: AppColors.error, size: 24),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                Text('Hey $userName!', style: textTheme.displayMedium?.copyWith(fontSize: 28)),
                const SizedBox(height: 04),
                Text(
                  'Blockchain Registry Dashboard', 
                  style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary)
                ),
                
                const SizedBox(height: 24),

                // --- FACILITY INFO CARD ---
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSizes.p16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppSizes.r12),
                    border: Border.all(color: AppColors.primary.withOpacity(0.1)),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.factory_rounded, color: AppColors.primary, size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              houseName, 
                              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)
                            )
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Divider(height: 1, color: AppColors.surface),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.verified_user_rounded, color: AppColors.primary, size: 18),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              "Certified by: $certBody", 
                              style: textTheme.bodySmall?.copyWith(color: AppColors.textSecondary)
                            )
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // --- RECENT ENTRIES HEADER ---
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text('Recent Entries', style: textTheme.titleLarge?.copyWith(fontSize: 20)),
                    TextButton(
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AllRecentEntriesScreen())),
                      child: Text('View All', style: textTheme.labelLarge?.copyWith(color: AppColors.primary)),
                    ),
                  ],
                ),
                const SizedBox(height: 08),

                // --- LIVE DATA LISTVIEW ---
                SizedBox(
                  height: 130, // Increased slightly for better text breathing room
                  child: FutureBuilder<List<Map<String, dynamic>>>(
                    future: _recentEntries,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator(color: AppColors.primary));
                      }
                      
                      if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
                        return Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(AppSizes.r12),
                          ),
                          child: Text("No blockchain records found.", style: textTheme.bodySmall),
                        );
                      }

                      return ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: snapshot.data!.length,
                        itemBuilder: (context, index) {
                          final item = snapshot.data![index];
                          return _RecentEntryCard(
                            batch: '#${item['batchNumber']}',
                            product: item['productName'],
                            // units: '${item['productWeight']} ${item['unit'] ?? 'KG'}',
                            date: item['date'],
                            textTheme: textTheme,
                          );
                        },
                      );
                    },
                  ),
                ),

                const SizedBox(height: 32),

                // --- NEW ENTRY BUTTON CARD ---
                GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AddNewEntryScreen())),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSizes.p24),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1), 
                      borderRadius: BorderRadius.circular(AppSizes.r16)
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text('New Entry', style: textTheme.titleLarge?.copyWith(fontSize: 22)),
                              const SizedBox(height: 8),
                              Text(
                                'Record a new meat batch for blockchain verification', 
                                style: textTheme.bodySmall?.copyWith(color: AppColors.textSecondary, height: 1.4)
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.primary, 
                            borderRadius: BorderRadius.circular(AppSizes.r12)
                          ),
                          child: const Icon(Icons.add_rounded, color: Colors.white, size: 32),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RecentEntryCard extends StatelessWidget {
  final String batch, product, date;
  final TextTheme textTheme;

  const _RecentEntryCard({
    required this.batch,
    required this.product,
    // required this.units,
    required this.date,
    required this.textTheme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 190, maxWidth: 240),
      margin: const EdgeInsets.only(right: 16, bottom: 4),
      padding: const EdgeInsets.all(AppSizes.p16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSizes.r12),
        border: Border.all(color: AppColors.surface),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6, offset: const Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  batch,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              // Text(
              //   units,
              //   style: textTheme.labelLarge?.copyWith(
              //     color: AppColors.primary,
              //     fontWeight: FontWeight.w900,
              //   ),
              // ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            product,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
          ),
          const Spacer(),
          Text(
            date,
            style: textTheme.labelSmall?.copyWith(color: AppColors.textSecondary, fontSize: 10),
          ),
        ],
      ),
    );
  }
}