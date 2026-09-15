import 'package:flutter/material.dart';

/// Centralized color system for CRESCO Message.
///
/// These colors form the foundation of the CRESCO Message visual identity.
/// Individual screens should use this class instead of defining arbitrary
/// colors throughout the application.
abstract final class CrescoColors {
  // ─────────────────────────────────────────────────────────────────────────
  // Brand
  // ─────────────────────────────────────────────────────────────────────────

  /// Primary CRESCO blue.
  static const Color primary = Color(0xFF2563EB);

  /// Deeper blue used for emphasis and pressed states.
  static const Color primaryDark = Color(0xFF1D4ED8);

  /// Supporting CRESCO purple.
  static const Color secondary = Color(0xFF7C3AED);

  /// Additional accent for selected/highlighted elements.
  static const Color accent = Color(0xFF4F46E5);

  // ─────────────────────────────────────────────────────────────────────────
  // Brand Gradient
  // ─────────────────────────────────────────────────────────────────────────

  /// The primary CRESCO blue → purple brand gradient.
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[
      primary,
      secondary,
    ],
  );

  // ─────────────────────────────────────────────────────────────────────────
  // Light Theme
  // ─────────────────────────────────────────────────────────────────────────

  static const Color lightBackground = Color(0xFFF8FAFC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFF1F5F9);

  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF64748B);
  static const Color lightTextTertiary = Color(0xFF94A3B8);

  static const Color lightBorder = Color(0xFFE2E8F0);

  // ─────────────────────────────────────────────────────────────────────────
  // Dark Theme
  // ─────────────────────────────────────────────────────────────────────────

  static const Color darkBackground = Color(0xFF0B1120);
  static const Color darkSurface = Color(0xFF111827);
  static const Color darkSurfaceVariant = Color(0xFF1E293B);

  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFFCBD5E1);
  static const Color darkTextTertiary = Color(0xFF94A3B8);

  static const Color darkBorder = Color(0xFF334155);

  // ─────────────────────────────────────────────────────────────────────────
  // Semantic Colors
  // ─────────────────────────────────────────────────────────────────────────

  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFD97706);
  static const Color error = Color(0xFFDC2626);
  static const Color info = Color(0xFF0284C7);

  // ─────────────────────────────────────────────────────────────────────────
  // Emergency
  // ─────────────────────────────────────────────────────────────────────────

  /// Used for emergency actions and emergency-state emphasis.
  ///
  /// Emergency UI should remain clear and intentional rather than making
  /// the entire application visually alarming.
  static const Color emergency = Color(0xFFDC2626);
}