import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zentify/core/constants/widgets/app_button.dart';
import 'package:zentify/core/constants/widgets/app_card.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/routes/app_routes.dart';

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  int selectedRole = 0; 
  bool hasInteracted = false;

  String get _dynamicButtonText {
    if (selectedRole == 1) return '${AppStrings.getStarted} as ${AppStrings.user}';
    if (selectedRole == 2) return '${AppStrings.getStarted} as Vendor';
    return AppStrings.getStarted;
  }

  void _handleRoleSelection(int role) {
    setState(() {
      if (selectedRole == role) {
        selectedRole = 0;
      } else {
        selectedRole = role;
        hasInteracted = true;
      }
    });
  }

  void _navigateToNextScreen() {
    if (selectedRole == 1) {
      Navigator.pushNamed(context, AppRoutes.userHome);
    } else if (selectedRole == 2) {
      Navigator.pushNamed(context, AppRoutes.vendorLogin);
    }
  }

  Future<void> _showExitConfirmation() async {
    final textTheme = Theme.of(context).textTheme;
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text(AppStrings.exit, style: textTheme.titleLarge),
        content: Text('Are you sure you want to exit?', style: textTheme.bodyMedium),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: textTheme.labelLarge?.copyWith(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () => SystemNavigator.pop(),
            child: Text('Yes', style: textTheme.labelLarge?.copyWith(color: AppColors.error)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.p24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      AppStrings.selectRoleTitle,
                      style: textTheme.displayMedium?.copyWith(fontSize: 28),
                    ),
                  ),
                  TextButton(
                    onPressed: _showExitConfirmation,
                    child: Text(
                      AppStrings.exit, 
                      style: textTheme.labelLarge?.copyWith(color: AppColors.textSecondary)
                    ),
                  ),
                ],
              ),
              Text(
                AppStrings.selectRoleSubtitle, 
                style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary)
              ),
              
              const SizedBox(height: 40),

              // USER CARD
              GestureDetector(
                onTap: () => _handleRoleSelection(1),
                child: AppCard(
                  isSelected: selectedRole == 1,
                  // Adding padding here increases the overall card height
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: _buildCardContent(
                      textTheme: textTheme,
                      title: AppStrings.user,
                      desc: 'Browse products and verify authenticity before purchase.',
                      imagePath: 'assets/images/user_image.png',
                      imageLeft: true,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24), // Increased spacing between cards

              // VENDOR CARD
              GestureDetector(
                onTap: () => _handleRoleSelection(2),
                child: AppCard(
                  isSelected: selectedRole == 2,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: _buildCardContent(
                      textTheme: textTheme,
                      title: AppStrings.vendor,
                      desc: 'Manage batches, track verification, and control inventory.',
                      imagePath: 'assets/images/admin_image.png',
                      imageLeft: false,
                    ),
                  ),
                ),
              ),

              const Spacer(),

              if (hasInteracted)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AppButton(
                    text: _dynamicButtonText,
                    onPressed: selectedRole != 0 ? _navigateToNextScreen : null,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCardContent({
    required TextTheme textTheme,
    required String title,
    required String desc,
    required String imagePath,
    required bool imageLeft,
  }) {
    return Row(
      children: [
        if (imageLeft) _buildImage(imagePath),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title, 
                  style: textTheme.titleLarge?.copyWith(fontSize: 20) // Slightly larger font
                ),
                const SizedBox(height: 6),
                Text(
                  desc, 
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.5,
                    fontSize: 13, // Slightly larger font for better readability
                  ),
                  maxLines: 3, // Allowed one more line for the larger card
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
        if (!imageLeft) _buildImage(imagePath),
      ],
    );
  }

  Widget _buildImage(String path) {
    return Container(
      width: 90, // Increased from 70
      height: 90, // Increased from 70
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSizes.r12),
        color: AppColors.surface,
      ),
      child: Image.asset(
        path, 
        fit: BoxFit.contain, 
        errorBuilder: (c, e, s) => const Icon(Icons.person, color: Colors.grey, size: 40)
      ),
    );
  }
}