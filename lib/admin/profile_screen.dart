// lib/admin_profile_screen.dart
import 'package:flutter/material.dart';

// Color Definitions (Reusing from previous steps)
const Color _kPrimaryColor = Color(0xFF00C79A);
const Color _kCardBackground = Color(0xFFE6F8F3);
const Color _kActionColor = Color(0xFFFF5252); // Red for Logout/Disconnect

class AdminProfileScreen extends StatelessWidget {
  const AdminProfileScreen({super.key});

  // Reusable Widget for an Info Card with multiple rows
  Widget _buildInfoCard({
    required String title,
    required List<Widget> details,
    List<Widget>? actionButtons,
    String? description,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      margin: const EdgeInsets.only(bottom: 20.0),
      decoration: BoxDecoration(
        color: _kCardBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Title and Action Buttons Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              if (actionButtons != null)
                Row(
                  children: actionButtons,
                ),
            ],
          ),
          
          const Divider(color: Colors.white, height: 16),
          
          // Details List
          ...details,

          // Optional Description Text (for App Info section)
          if (description != null) ...[
            const SizedBox(height: 10),
            Text(
              description,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[700],
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // Reusable Widget for a single detail row (Icon, Label, Value)
  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
    required Color iconColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 18, color: iconColor),
          const SizedBox(width: 8),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[700],
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Reusable Widget for Card Action Buttons
  Widget _buildActionButton(String text, Color color, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(left: 8.0),
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color, width: 1),
          ),
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      
      // --- 1. Bottom Navigation Bar ---
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.white,
        selectedItemColor: _kPrimaryColor,
        unselectedItemColor: Colors.grey,
        currentIndex: 1, // Profile is the second tab (index 1)
        showSelectedLabels: true,
        showUnselectedLabels: false,
        type: BottomNavigationBarType.fixed,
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
          if (index == 0) {
            // Placeholder: Navigate back to Admin Home Screen
            Navigator.pop(context); 
            debugPrint('Navigating to Home');
          }
        },
      ),
      
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // --- 2. Title and Subtitle ---
              const Text(
                'My Profile',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Manage Your Account',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 32),

              // --- 3. Google Account Card ---
              _buildInfoCard(
                title: 'Google Account',
                actionButtons: [
                  _buildActionButton('Logout', _kActionColor, () {
                    debugPrint('Logout Pressed');
                    // Implement Logout logic
                  }),
                ],
                details: [
                  _buildDetailRow(
                    icon: Icons.person_outline,
                    label: 'Username',
                    value: 'sheikhAli_082',
                    iconColor: _kPrimaryColor,
                  ),
                  _buildDetailRow(
                    icon: Icons.email_outlined,
                    label: 'Gmail',
                    value: 'sheikhali82@gmail.com',
                    iconColor: _kPrimaryColor,
                  ),
                ],
              ),

              // --- 4. Web3 Wallet Card ---
              _buildInfoCard(
                title: 'Web3 Wallet',
                actionButtons: [
                  _buildActionButton('Change', _kPrimaryColor, () {
                    debugPrint('Change Wallet Pressed');
                    // Implement change wallet logic
                  }),
                  _buildActionButton('Disconnect', _kActionColor, () {
                    debugPrint('Disconnect Wallet Pressed');
                    // Implement disconnect wallet logic
                  }),
                ],
                details: [
                  _buildDetailRow(
                    icon: Icons.account_balance_wallet_outlined,
                    label: 'Wallet Address',
                    value: '0X08Ac...B02C7T',
                    iconColor: _kPrimaryColor,
                  ),
                  _buildDetailRow(
                    icon: Icons.attach_money_outlined,
                    label: 'Balance',
                    value: '2.56 ETH',
                    iconColor: _kPrimaryColor,
                  ),
                ],
              ),

              // --- 5. App Info Card ---
              _buildInfoCard(
                title: 'App Info',
                details: [], // No standard details needed for this section
                description: 'Zentify empowers admins to record, track, and authenticate halal meat data with complete transparency',
              ),
            ],
          ),
        ),
      ),
    );
  }
}