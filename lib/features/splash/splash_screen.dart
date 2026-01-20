import 'dart:async';
import 'package:flutter/material.dart';
import 'package:zentify/core/constants/widgets/loading_indicator.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/routes/app_routes.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Navigate using the central routing system after 3 seconds
    Timer(
      const Duration(seconds: 3),
      () => Navigator.pushReplacementNamed(context, AppRoutes.roleSelection),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            // The Branded Logo
            Image.asset(
              'assets/images/zentify_logo.png',
              height: 60,
              errorBuilder: (context, error, stackTrace) => const Icon(
                Icons.eco,
                size: 60,
                color: AppColors.primary,
              ),
            ),
            
            SizedBox(height: screenHeight * 0.2), 

            // Using the shared branded loading indicator
            const AppLoadingIndicator(),
          ],
        ),
      ),
    );
  }
}