import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Background layers
  static const Color background = Color(0xFF0A0E1A);
  static const Color surface = Color(0xFF10131B);
  static const Color surfaceContainer = Color(0xFF1D1F27);
  static const Color surfaceContainerHigh = Color(0xFF272A32);
  static const Color cardSurface = Color(0xFF161C2D);
  static const Color cardBorder = Color(0xFF232D45);

  // Primary palette
  static const Color primary = Color(0xFF2979FF);
  static const Color primaryLight = Color(0xFF70A1FF);
  static const Color primaryDark = Color(0xFF1565C0);
  static const Color onPrimary = Color(0xFF002D6E);

  // Semantic colors
  static const Color success = Color(0xFF00897B);
  static const Color successLight = Color(0xFF26C6A2);
  static const Color warning = Color(0xFFF57C00);
  static const Color warningLight = Color(0xFFFFB74D);
  static const Color error = Color(0xFFD32F2F);
  static const Color errorLight = Color(0xFFFF5252);
  static const Color info = Color(0xFF2979FF);

  // Text
  static const Color textPrimary = Color(0xFFE1E2ED);
  static const Color textSecondary = Color(0xFFC2C6D7);
  static const Color textMuted = Color(0xFF8C90A0);
  static const Color outline = Color(0xFF424655);

  // Status colors
  static const Color connected = Color(0xFF00C853);
  static const Color disconnected = Color(0xFFFF5252);
  static const Color idle = Color(0xFFFFB74D);
  static const Color walking = Color(0xFF40C4FF);
  static const Color fall = Color(0xFFFF1744);
}

class AppTheme {
  static ThemeData get darkTheme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: const ColorScheme.dark(
          surface: AppColors.surface,
          primary: AppColors.primary,
          onPrimary: Colors.white,
          secondary: AppColors.primaryLight,
          error: AppColors.error,
          onSurface: AppColors.textPrimary,
          outline: AppColors.outline,
        ),
        textTheme: GoogleFonts.interTextTheme(
          const TextTheme(
            displayLarge: TextStyle(
              fontSize: 48, fontWeight: FontWeight.w700,
              color: AppColors.textPrimary, letterSpacing: -0.02 * 48,
            ),
            headlineLarge: TextStyle(
              fontSize: 32, fontWeight: FontWeight.w700,
              color: AppColors.textPrimary, letterSpacing: -0.01 * 32,
            ),
            headlineMedium: TextStyle(
              fontSize: 24, fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            titleLarge: TextStyle(
              fontSize: 20, fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            titleMedium: TextStyle(
              fontSize: 16, fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
            bodyLarge: TextStyle(
              fontSize: 16, fontWeight: FontWeight.w400,
              color: AppColors.textPrimary,
            ),
            bodyMedium: TextStyle(
              fontSize: 14, fontWeight: FontWeight.w400,
              color: AppColors.textSecondary,
            ),
            labelLarge: TextStyle(
              fontSize: 14, fontWeight: FontWeight.w600,
              color: AppColors.textPrimary, letterSpacing: 0.05 * 14,
            ),
            labelMedium: TextStyle(
              fontSize: 12, fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.surface,
          foregroundColor: AppColors.textPrimary,
          elevation: 0,
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          color: AppColors.cardSurface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.cardBorder, width: 1),
          ),
          margin: const EdgeInsets.all(0),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.surfaceContainer,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.outline),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.outline),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.primary, width: 2),
          ),
          labelStyle: const TextStyle(color: AppColors.textSecondary),
          hintStyle: const TextStyle(color: AppColors.textMuted),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 56),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: const TextStyle(
              fontSize: 16, fontWeight: FontWeight.w600,
            ),
            elevation: 0,
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary,
            side: const BorderSide(color: AppColors.primary, width: 1.5),
            minimumSize: const Size(double.infinity, 56),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: const TextStyle(
              fontSize: 16, fontWeight: FontWeight.w600,
            ),
          ),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: AppColors.surface,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.textMuted,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
        ),
        dividerTheme: const DividerThemeData(
          color: AppColors.outline,
          thickness: 1,
        ),
        chipTheme: ChipThemeData(
          backgroundColor: AppColors.surfaceContainerHigh,
          selectedColor: AppColors.primary.withValues(alpha: 0.2),
          labelStyle: const TextStyle(
            color: AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.w500,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: AppColors.outline),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: AppColors.surfaceContainerHigh,
          contentTextStyle: const TextStyle(color: AppColors.textPrimary),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          behavior: SnackBarBehavior.floating,
        ),
      );

  static ThemeData get lightTheme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF0F4FF),
        colorScheme: const ColorScheme.light(
          primary: AppColors.primary,
          onPrimary: Colors.white,
          secondary: AppColors.primaryLight,
          error: AppColors.error,
        ),
        textTheme: GoogleFonts.interTextTheme(),
      );
}
