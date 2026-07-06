import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  static const displayLarge = TextStyle(
    fontSize: 36, fontWeight: FontWeight.w700,
    color: AppColors.textPrimary, letterSpacing: -1,
  );
  static const headlineMedium = TextStyle(
    fontSize: 22, fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );
  static const titleLarge = TextStyle(
    fontSize: 18, fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );
  static const bodyMedium = TextStyle(
    fontSize: 14, fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );
  static const labelSmall = TextStyle(
    fontSize: 11, fontWeight: FontWeight.w500,
    color: AppColors.textMuted, letterSpacing: 0.5,
  );
  static const statValue = TextStyle(
    fontSize: 28, fontWeight: FontWeight.w700,
    color: AppColors.primary, letterSpacing: -0.5,
  );
  static const statValueOrange = TextStyle(
    fontSize: 28, fontWeight: FontWeight.w700,
    color: AppColors.secondary, letterSpacing: -0.5,
  );
}