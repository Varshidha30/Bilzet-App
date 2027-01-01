import 'package:flutter/material.dart';

abstract final class AppColors {
  static const primary = Color(0xFF1565D8);
  static const navy = Color(0xFF0B2A5B);
  static const background = Color(0xFFF5F8FF);
  static const success = Color(0xFF18A957);
}

// Uses the platform font. To change it, add fontFamily here.
final appTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,
  colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary, primary: AppColors.primary),
  scaffoldBackgroundColor: AppColors.background,
  appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background, foregroundColor: AppColors.navy),
);
