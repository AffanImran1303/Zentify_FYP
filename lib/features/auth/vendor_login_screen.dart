import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:zentify/core/constants/widgets/app_button.dart';
import 'package:zentify/features/admin/slaughterhouse/slaughterhouse_selection_screen.dart';
import 'package:zentify/providers/auth_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';

class VendorLoginScreen extends StatelessWidget {
  const VendorLoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.p24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Back Button - Consistent with Map Screen Style
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded, 
                  color: AppColors.textPrimary, 
                  size: 24
                ),
                onPressed: () => Navigator.pop(context),
              ),
              
              const SizedBox(height: 20),

              // Illustration
              Center(
                child: Image.asset(
                  'assets/images/signUp&login.png', 
                  height: 220, 
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 200,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppSizes.p24),
                    ),
                    child: const Icon(
                      Icons.admin_panel_settings_rounded, 
                      size: 80, 
                      color: AppColors.primary
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 40),

              // Main Header using displayMedium (Weight 900)
              Text(
                'Get Started with\nGoogle',
                style: textTheme.displayMedium?.copyWith(
                  fontSize: 32,
                  height: 1.1,
                  color: AppColors.textPrimary,
                ),
              ),
              
              const SizedBox(height: 16),

              // Subtitle using bodyMedium
              Text(
                'Use your Google account to quickly log in and start managing halal batches.',
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),
              
              const Spacer(),

              // Standardized App Button with Loading State
              AppButton(
                text: context.watch<AuthProvider>().isLoading 
                    ? 'Connecting...' 
                    : 'Login with Google',
                leading: Image.asset(
                  'assets/icons/googleLogo.png',
                  height: 22,
                  width: 22,
                ),
                onPressed: context.watch<AuthProvider>().isLoading 
                    ? null 
                    : () async {
                        final authProvider = Provider.of<AuthProvider>(context, listen: false);
                        await authProvider.login();
                        
                        if (authProvider.user != null && context.mounted) {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (context) => const MySlaughterHouseScreen()),
                          );
                        }
                      },
              ),

              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}