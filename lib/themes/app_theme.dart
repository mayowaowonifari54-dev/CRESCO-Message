import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_text_styles.dart';

/// Centralized Material theme configuration for CRESCO Message.
abstract final class CrescoTheme {
  // ─────────────────────────────────────────────────────────────────────────
  // Light Theme
  // ─────────────────────────────────────────────────────────────────────────

  static ThemeData get light {
    final ColorScheme colorScheme = ColorScheme.fromSeed(
      seedColor: CrescoColors.primary,
      brightness: Brightness.light,
    ).copyWith(
      primary: CrescoColors.primary,
      onPrimary: Colors.white,
      secondary: CrescoColors.secondary,
      onSecondary: Colors.white,
      surface: CrescoColors.lightSurface,
      onSurface: CrescoColors.lightTextPrimary,
      error: CrescoColors.error,
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: CrescoColors.lightBackground,
      fontFamily: 'Roboto',
      textTheme: _lightTextTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: CrescoColors.lightBackground,
        foregroundColor: CrescoColors.lightTextPrimary,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: CrescoColors.lightSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(
            color: CrescoColors.lightBorder,
          ),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: CrescoColors.lightSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: CrescoColors.lightBorder,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: CrescoColors.lightBorder,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: CrescoColors.primary,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: CrescoColors.error,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: CrescoColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 14,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: CrescoTextStyles.labelLarge.copyWith(
            color: Colors.white,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: CrescoColors.primary,
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 14,
          ),
          side: const BorderSide(
            color: CrescoColors.primary,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: CrescoTextStyles.labelLarge.copyWith(
            color: CrescoColors.primary,
          ),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: CrescoColors.lightBorder,
        thickness: 1,
        space: 1,
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Dark Theme
  // ─────────────────────────────────────────────────────────────────────────

  static ThemeData get dark {
    final ColorScheme colorScheme = ColorScheme.fromSeed(
      seedColor: CrescoColors.primary,
      brightness: Brightness.dark,
    ).copyWith(
      primary: CrescoColors.primary,
      onPrimary: Colors.white,
      secondary: CrescoColors.secondary,
      onSecondary: Colors.white,
      surface: CrescoColors.darkSurface,
      onSurface: CrescoColors.darkTextPrimary,
      error: CrescoColors.error,
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: CrescoColors.darkBackground,
      fontFamily: 'Roboto',
      textTheme: _darkTextTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: CrescoColors.darkBackground,
        foregroundColor: CrescoColors.darkTextPrimary,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: CrescoColors.darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(
            color: CrescoColors.darkBorder,
          ),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: CrescoColors.darkSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: CrescoColors.darkBorder,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: CrescoColors.darkBorder,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: CrescoColors.primary,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: CrescoColors.error,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: CrescoColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 14,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: CrescoTextStyles.labelLarge.copyWith(
            color: Colors.white,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: CrescoColors.primary,
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 14,
          ),
          side: const BorderSide(
            color: CrescoColors.primary,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: CrescoTextStyles.labelLarge.copyWith(
            color: CrescoColors.primary,
          ),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: CrescoColors.darkBorder,
        thickness: 1,
        space: 1,
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Typography
  // ─────────────────────────────────────────────────────────────────────────

  static TextTheme get _lightTextTheme {
    return const TextTheme(
      displayLarge: CrescoTextStyles.displayLarge,
      displayMedium: CrescoTextStyles.displayMedium,
      headlineLarge: CrescoTextStyles.headlineLarge,
      headlineMedium: CrescoTextStyles.headlineMedium,
      headlineSmall: CrescoTextStyles.headlineSmall,
      bodyLarge: CrescoTextStyles.bodyLarge,
      bodyMedium: CrescoTextStyles.bodyMedium,
      bodySmall: CrescoTextStyles.bodySmall,
      labelLarge: CrescoTextStyles.labelLarge,
      labelMedium: CrescoTextStyles.labelMedium,
      labelSmall: CrescoTextStyles.labelSmall,
    );
  }

  static TextTheme get _darkTextTheme {
    return const TextTheme(
      displayLarge: CrescoTextStyles.displayLarge,
      displayMedium: CrescoTextStyles.displayMedium,
      headlineLarge: CrescoTextStyles.headlineLarge,
      headlineMedium: CrescoTextStyles.headlineMedium,
      headlineSmall: CrescoTextStyles.headlineSmall,
      bodyLarge: CrescoTextStyles.bodyLarge,
      bodyMedium: CrescoTextStyles.bodyMedium,
      bodySmall: CrescoTextStyles.bodySmall,
      labelLarge: CrescoTextStyles.labelLarge,
      labelMedium: CrescoTextStyles.labelMedium,
      labelSmall: CrescoTextStyles.labelSmall,
    );
  }
}