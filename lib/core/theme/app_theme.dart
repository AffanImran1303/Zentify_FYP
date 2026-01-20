import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Poppins', // Keep Poppins as the base
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        error: AppColors.error,
        surface: AppColors.surface,
      ),
      
      // Global Text Styling
      textTheme: const TextTheme(
        // Used for "Find Verified Halal..."
        displayMedium: TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.w900, // Extra Bold/Black
          fontSize: 26,
          height: 1.1,
          letterSpacing: -0.5,
        ),
        // Used for "Featured Stores" section titles
        titleLarge: TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.w800, // Heavy Bold
          fontSize: 20,
          letterSpacing: -0.5,
        ),
        // Used for Subtitles
        bodyMedium: TextStyle(
          color: Colors.black87,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        // Used for small grey text
        bodySmall: TextStyle(
          color: Colors.black54,
          fontSize: 12,
          fontWeight: FontWeight.w400,
        ),
        // Used for labels like "Verified" or "See All"
        labelLarge: TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.bold,
          fontSize: 13,
        ),
      ),

      // Global Button Styling
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 16,
            fontWeight: FontWeight.w700, // Bold buttons
            letterSpacing: 0.5,
          ),
        ),
      ),
      
      // Apply styling to AppBars globally
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: 'Poppins',
          color: Colors.black,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: IconThemeData(color: Colors.black),
      ),
    );
  }
}