import 'package:flutter/material.dart';
import 'package:zentify/core/constants/app_colors.dart';
import 'package:zentify/core/constants/app_sizes.dart';


class AppCard extends StatelessWidget {
  final Widget child;
  final Color? color;
  final bool isSelected;

  const AppCard({
    super.key,
    required this.child,
    this.color,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.p16),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.surface : (color ?? Colors.white),
        borderRadius: BorderRadius.circular(AppSizes.r20),
        border: Border.all(
          color: isSelected ? AppColors.primary : Colors.black.withOpacity(0.1),
          width: isSelected ? 2.0 : 1.0,
        ),
      ),
      child: child,
    );
  }
}