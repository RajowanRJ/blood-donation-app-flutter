import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFFC0392B);
  static const Color secondary = Color(0xFFFADBD8);
  static const Color accent = Color(0xFFFDFEFE);
  static const Color cardBg = Color(0xFFFDECEA);
  static const Color buttonActive = Color(0xFFC0392B);
  static const Color buttonText = Color(0xFFFFFFFF);
  static const Color subtitle = Color(0xFF7F8C8D);
  static const Color background = Color(0xFFFFFFFF);
}

class AppTextStyles {
  static const TextStyle appTitle = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.bold,
    color: AppColors.primary,
  );
  
  static const TextStyle developerName = TextStyle(
    fontSize: 11,
    fontStyle: FontStyle.italic,
    color: AppColors.subtitle,
  );
  
  static const TextStyle sectionHeader = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
  );
  
  static const TextStyle bodyText = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
  );
  
  static const TextStyle inputLabel = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
  );
}

final ThemeData appTheme = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary, background: AppColors.background),
  scaffoldBackgroundColor: AppColors.background,
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.buttonActive,
      foregroundColor: AppColors.buttonText,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 0,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    )
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: AppColors.background,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: Colors.grey.shade300),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: Colors.grey.shade300),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: AppColors.primary, width: 2),
    ),
    labelStyle: AppTextStyles.inputLabel,
  ),
);
