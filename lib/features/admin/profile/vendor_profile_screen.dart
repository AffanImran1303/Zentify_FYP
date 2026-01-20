// lib/features/admin/profile/vendor_profile_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:zentify/data/blockchain/services.dart';
import 'package:zentify/features/auth/role_selection_screen.dart';
import 'package:zentify/providers/auth_provider.dart';
import 'package:web3dart/web3dart.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';

class AdminProfileScreen extends StatefulWidget {
  const AdminProfileScreen({super.key});

  @override
  State<AdminProfileScreen> createState() => _AdminProfileScreenState();
}

class _AdminProfileScreenState extends State<AdminProfileScreen> {
  bool _showActivity = false;
  final EtherscanService _etherscanService = EtherscanService();

  String _deriveAddress(String? privKey) {
    if (privKey == null || privKey.isEmpty) return "N/A";
    try {
      final credentials = EthPrivateKey.fromHex(privKey);
      return credentials.address.hex;
    } catch (e) {
      return "Invalid Wallet";
    }
  }

  void _showWalletDrawer(BuildContext context, String? privKey, String? publicAddress, TextTheme textTheme) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    authProvider.refreshBalance(privKey);
    _showActivity = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setDrawerState) => Container(
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.p24)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(2)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Image.asset('assets/images/zentify_logo.png', height: 20),
                    IconButton(
                      icon: const Icon(Icons.refresh_rounded, color: AppColors.primary),
                      onPressed: () => authProvider.refreshBalance(privKey),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSizes.p24),
                  child: Column(
                    children: [
                      Text('Total Balance', style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary)),
                      const SizedBox(height: 8),
                      Consumer<AuthProvider>(
                        builder: (context, provider, child) {
                          return Text(
                            '${provider.walletBalance.toStringAsFixed(4)} ETH',
                            style: textTheme.displayMedium?.copyWith(
                              color: AppColors.primary,
                              fontSize: 36,
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 32),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildWalletAction(Icons.arrow_upward_rounded, "Send", () {}, textTheme),
                          _buildWalletAction(Icons.arrow_downward_rounded, "Receive", () {}, textTheme),
                          _buildWalletAction(
                            Icons.history_rounded,
                            "Activity",
                            () => setDrawerState(() => _showActivity = !_showActivity),
                            textTheme,
                            isActive: _showActivity,
                          ),
                        ],
                      ),
                      if (_showActivity) ...[
                        const SizedBox(height: 30),
                        _buildActivityContainer(setDrawerState, publicAddress!, textTheme),
                      ],
                      const SizedBox(height: 40),
                      Container(
                        padding: const EdgeInsets.all(AppSizes.p16),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(AppSizes.r12),
                        ),
                        child: Column(
                          children: [
                            Text("Wallet Address", style: textTheme.labelSmall?.copyWith(color: AppColors.textSecondary)),
                            const SizedBox(height: 8),
                            Text(
                              publicAddress ?? "N/A",
                              textAlign: TextAlign.center,
                              style: textTheme.bodySmall?.copyWith(
                                fontFamily: 'monospace',
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextButton.icon(
                              onPressed: () {
                                Clipboard.setData(ClipboardData(text: publicAddress ?? ""));
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Address Copied")));
                              },
                              icon: const Icon(Icons.copy_rounded, size: 16),
                              label: Text("Copy Address", style: textTheme.labelLarge?.copyWith(color: AppColors.primary)),
                            )
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActivityContainer(StateSetter setDrawerState, String address, TextTheme textTheme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.p16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSizes.r16),
        border: Border.all(color: AppColors.surface),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Recent Activities", style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
              IconButton(
                icon: const Icon(Icons.close_rounded, size: 20, color: AppColors.textSecondary),
                onPressed: () => setDrawerState(() => _showActivity = false),
              ),
            ],
          ),
          const Divider(height: 10),
          FutureBuilder<List<Map<String, dynamic>>>(
            future: _etherscanService.fetchTransactions(address),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator(strokeWidth: 2)));
              }
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return Center(child: Padding(padding: const EdgeInsets.all(20), child: Text("No transactions found", style: textTheme.bodySmall)));
              }
              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: snapshot.data!.length > 5 ? 5 : snapshot.data!.length,
                itemBuilder: (context, index) {
                  final tx = snapshot.data![index];
                  final date = DateTime.fromMillisecondsSinceEpoch(int.parse(tx['timeStamp']) * 1000);
                  final String formattedTime = "${date.day}/${date.month} ${date.hour}:${date.minute}";
                  final bool isContract = tx['to'].toString().isEmpty || tx['input'] != "0x";

                  return _activityItem(
                    isContract ? "Contract Call" : "Transfer ETH",
                    tx['isError'] == "0" ? "Success" : "Failed",
                    formattedTime,
                    tx['hash'],
                    textTheme,
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _activityItem(String title, String status, String time, String hash, TextTheme textTheme) {
    final bool isSuccess = status == "Success";
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: (isSuccess ? AppColors.primary : AppColors.error).withOpacity(0.1),
            child: Icon(isSuccess ? Icons.check_rounded : Icons.priority_high_rounded, size: 14, color: isSuccess ? AppColors.primary : AppColors.error),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600)),
                Text("${hash.substring(0, 6)}...${hash.substring(hash.length - 4)}", style: textTheme.labelSmall?.copyWith(fontFamily: 'monospace', color: AppColors.textSecondary)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(status, style: textTheme.labelSmall?.copyWith(color: isSuccess ? AppColors.primary : AppColors.error, fontWeight: FontWeight.bold)),
              Text(time, style: textTheme.labelSmall?.copyWith(fontSize: 9, color: AppColors.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWalletAction(IconData icon, String label, VoidCallback onTap, TextTheme textTheme, {bool isActive = false}) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(30),
          child: CircleAvatar(
            radius: 28,
            backgroundColor: isActive ? AppColors.textPrimary : AppColors.primary,
            child: Icon(icon, color: Colors.white),
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600)),
      ],
    );
  }

  Future<void> _handleLogout(BuildContext context, AuthProvider authProvider, TextTheme textTheme) async {
    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text('Confirm Logout', style: textTheme.titleLarge),
        content: Text('Are you sure you want to log out?', style: textTheme.bodyMedium),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text('No', style: textTheme.labelLarge?.copyWith(color: AppColors.textSecondary))),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text('Logout', style: textTheme.labelLarge?.copyWith(color: AppColors.error, fontWeight: FontWeight.bold))),
        ],
      ),
    );
    if (confirm == true) {
      await authProvider.logout();
      if (context.mounted) {
        Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (context) => const RoleSelectionScreen()), (route) => false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.user;
    final publicAddress = _deriveAddress(user?.privKey);

    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.white,
        selectedItemColor: AppColors.primary,
        currentIndex: 1,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
        onTap: (index) { if (index == 0) Navigator.pop(context); },
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.p24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('My Profile', style: textTheme.displayMedium?.copyWith(fontSize: 28)),
                      const SizedBox(height: 6),
                      Text('Manage Your Account', style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary)),
                    ],
                  ),
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    backgroundImage: user?.userInfo?.profileImage != null ? NetworkImage(user!.userInfo!.profileImage!) : null,
                    child: user?.userInfo?.profileImage == null ? const Icon(Icons.person_rounded, color: AppColors.primary) : null,
                  ),
                ],
              ),
              const SizedBox(height: 32),
              _buildInfoCard(
                textTheme: textTheme,
                title: 'Google Account',
                actionButtons: [
                  TextButton(
                    onPressed: () => _handleLogout(context, authProvider, textTheme),
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.error.withOpacity(0.1),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    child: Text('Logout', style: textTheme.labelSmall?.copyWith(color: AppColors.error, fontWeight: FontWeight.bold)),
                  ),
                ],
                details: [
                  _buildDetailRow(icon: Icons.person_outline, label: 'Name', value: user?.userInfo?.name ?? 'User', textTheme: textTheme),
                  _buildDetailRow(icon: Icons.email_outlined, label: 'Email', value: user?.userInfo?.email ?? 'N/A', textTheme: textTheme),
                ],
              ),
              _buildInfoCard(
                textTheme: textTheme,
                onTap: () => _showWalletDrawer(context, user?.privKey, publicAddress, textTheme),
                title: 'Web3 Wallet',
                actionButtons: [const Icon(Icons.open_in_new_rounded, size: 18, color: AppColors.primary)],
                details: [
                  _buildDetailRow(
                    icon: Icons.account_balance_wallet_outlined,
                    label: 'Address',
                    value: publicAddress != "N/A" ? "${publicAddress.substring(0, 10)}...${publicAddress.substring(publicAddress.length - 6)}" : 'Generating...',
                    textTheme: textTheme,
                  ),
                ],
              ),
              _buildInfoCard(
                textTheme: textTheme,
                title: 'My Slaughterhouse',
                description: 'This facility is linked to all your blockchain records.',
                details: [
                  _buildDetailRow(icon: Icons.business_outlined, label: 'Name', value: authProvider.selectedSlaughterHouse, textTheme: textTheme),
                  _buildDetailRow(icon: Icons.verified_user_outlined, label: 'Certified By', value: authProvider.selectedCertificationBody, textTheme: textTheme),
                  _buildDetailRow(icon: Icons.badge_outlined, label: 'Role', value: 'Authorized Vendor', textTheme: textTheme),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow({required IconData icon, required String label, required String value, required TextTheme textTheme}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 12),
          Text("$label: ", style: textTheme.bodySmall?.copyWith(color: AppColors.textSecondary)),
          Expanded(child: Text(value, style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
  }

  Widget _buildInfoCard({required TextTheme textTheme, required String title, required List<Widget> details, List<Widget>? actionButtons, String? description, VoidCallback? onTap}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(AppSizes.r12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.r12),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.p16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(title, style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  if (actionButtons != null) Row(children: actionButtons),
                ],
              ),
              const Divider(color: Colors.white, height: 24),
              ...details,
              if (description != null) ...[
                const SizedBox(height: 12),
                Text(description, style: textTheme.bodySmall?.copyWith(color: AppColors.textSecondary, height: 1.4)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}