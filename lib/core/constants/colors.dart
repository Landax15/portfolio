import 'package:flutter/material.dart';

class AppColors {
  static const primary = Color(0xFF7F00FF); // violet
  static const secondary = Color(0xFFE100FF); // rose
  static const darkPrimary = Color(0xFF1C1B2B); // noir nuit
  static const darkSecondary = Color(0xFF2E2C44);
  static const background = Color(0xFFF3F4F6);
  static const card = Colors.white;
}

class AppThemes {
  static final lightTheme = ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: ColorScheme.light(primary: AppColors.primary),
  );

  static final darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.darkPrimary,
    colorScheme: ColorScheme.dark(primary: AppColors.secondary),
  );
}
