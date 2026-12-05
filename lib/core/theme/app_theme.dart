// lib/core/theme/app_theme.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  AppColors._();

  // Page and card surfaces: primary canvas, raised section surface, cards, glass overlays.
  static const Color bgPrimary = Color(0xFFFFFFFF);
  static const Color bgSecondary = Color(0xFFF7F5F2);
  static const Color bgCard = Color(0xFFFFFFFF);
  static const Color bgGlass = Color(0x14FF9800);

  // Primary orange (#FF9800): buttons, links, highlights, and focus states.
  static const Color cyan = Color(0xFFFF9800);
  // Soft primary-orange glow for shadows and ambient highlights.
  static const Color cyanGlow = Color(0x40FF9800);
  // Deeper orange (#F57C00) for gradients and pressed/contrast states.
  static const Color cyanDim = Color(0xFFF57C00);
  // Secondary orange (#FB8C00): currently used anywhere a secondary accent is needed.
  static const Color purple = Color(0xFFFB8C00);
  // Soft secondary-orange glow for shadows.
  static const Color purpleGlow = Color(0x40FB8C00);
  // Dark orange (#EF6C00) for secondary gradients and depth.
  static const Color purpleDim = Color(0xFFEF6C00);
  // Warm orange accent for badges and decorative highlights.
  static const Color pink = Color(0xFFFF9800);

  // Text colors: primary content, supporting copy, and muted labels.
  static const Color textPrimary = Color(0xFF20201E);
  static const Color textSecondary = Color(0xFF5F5B56);
  static const Color textMuted = Color(0xFF858078);

  // Borders: orange-tinted glass edges and neutral subtle separators.
  static const Color borderGlass = Color(0x1FFF9800);
  static const Color borderSubtle = Color(0x1F20201E);

  // Hero backdrop gradient across the main landing section.
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFFFFF), Color(0xFFFAF8F5), Color(0xFFFFFFFF)],
  );

  // Orange gradient used for emphasized text and accents.
  static const LinearGradient cyanPurpleGradient = LinearGradient(
    colors: [cyan, cyanDim],
  );

  // Neutral card surface gradient.
  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFFFFF), Color(0xFFFAF8F5)],
  );
}

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.bgPrimary,
      colorScheme: const ColorScheme.light(
        primary: AppColors.cyan,
        secondary: AppColors.purple,
        surface: Colors.white,
      ),
      textTheme: GoogleFonts.manropeTextTheme(
        const TextTheme(
          displayLarge: TextStyle(
            fontSize: 72,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            letterSpacing: -2,
            height: 1.1,
          ),
          displayMedium: TextStyle(
            fontSize: 56,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            letterSpacing: -1.5,
            height: 1.1,
          ),
          displaySmall: TextStyle(
            fontSize: 40,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            letterSpacing: -1,
          ),
          headlineLarge: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
          headlineMedium: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
          titleLarge: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
          bodyLarge: TextStyle(
            fontSize: 16,
            color: AppColors.textSecondary,
            height: 1.7,
          ),
          bodyMedium: TextStyle(
            fontSize: 14,
            color: AppColors.textSecondary,
            height: 1.6,
          ),
        ),
      ),
    );
  }

  static ThemeData get dark {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.bgPrimary,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.cyan,
        secondary: AppColors.purple,
        surface: AppColors.bgSecondary,
      ),
      textTheme: GoogleFonts.manropeTextTheme(
        const TextTheme(
          displayLarge: TextStyle(
            fontSize: 72,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            letterSpacing: -2,
            height: 1.1,
          ),
          displayMedium: TextStyle(
            fontSize: 56,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            letterSpacing: -1.5,
            height: 1.1,
          ),
          displaySmall: TextStyle(
            fontSize: 40,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            letterSpacing: -1,
          ),
          headlineLarge: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
          headlineMedium: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
          titleLarge: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
          bodyLarge: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: AppColors.textSecondary,
            height: 1.7,
          ),
          bodyMedium: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: AppColors.textSecondary,
            height: 1.6,
          ),
        ),
      ),
    );
  }
}
