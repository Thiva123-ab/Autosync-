import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Centralized design tokens for the Admin Dashboard and related admin screens.
/// Supports both dark and light themes on a consistent 8pt spacing grid.
class AdminDesignTokens {
  AdminDesignTokens._();

  // Background Gradients
  static const List<Color> darkBackgroundGradient = [
    Color(0xFF0B1120),
    Color(0xFF111827),
  ];

  static const List<Color> lightBackgroundGradient = [
    Color(0xFFF4F7FC),
    Color(0xFFE9F0FA),
  ];

  // Surface & Card Colors
  static const Color darkCardColor = Color(0xFF151D2E);
  static const Color lightCardColor = Color(0xFFFFFFFF);

  static Color cardBorderColor(bool isDark) => isDark
      ? Colors.white.withValues(alpha: 0.08)
      : Colors.black.withValues(alpha: 0.06);

  static Color cardShadowColor(bool isDark) => isDark
      ? Colors.black.withValues(alpha: 0.35)
      : Colors.black.withValues(alpha: 0.06);

  // Text Colors (minimum 4.5:1 contrast)
  static const Color darkTextPrimary = Color(0xFFF9FAFB);
  static const Color darkTextSecondary = Color(0xFF9CA3AF);
  static const Color darkTextMuted = Color(0xFF6B7280);

  static const Color lightTextPrimary = Color(0xFF111827);
  static const Color lightTextSecondary = Color(0xFF4B5563);
  static const Color lightTextMuted = Color(0xFF6B7280);

  static Color textPrimary(bool isDark) => isDark ? darkTextPrimary : lightTextPrimary;
  static Color textSecondary(bool isDark) => isDark ? darkTextSecondary : lightTextSecondary;
  static Color textMuted(bool isDark) => isDark ? darkTextMuted : lightTextMuted;

  // Brand & Status Colors
  static const Color primaryAccent = Color(0xFF22D3EE);
  static const Color secondaryAccent = Color(0xFF0072FF);

  static const Color statusPending = Color(0xFF22D3EE); // Cyan/Teal
  static const Color statusInProgress = Color(0xFFF59E0B); // Amber/Orange
  static const Color statusCompleted = Color(0xFF10B981); // Emerald Green
  static const Color statusCancelled = Color(0xFFEF4444); // Red

  // Spacing (8pt grid)
  static const double spaceXs = 4.0;
  static const double spaceSm = 8.0;
  static const double spaceMd = 12.0;
  static const double spaceLg = 16.0;
  static const double spaceXl = 24.0;
  static const double spaceXxl = 32.0;

  // Radii
  static const double radiusCard = 16.0;
  static const double radiusIconTile = 12.0;
  static const double radiusPill = 999.0;
  static const double radiusNav = 28.0;

  // Minimum Touch Target
  static const double minTouchTarget = 44.0;

  // Typography
  static TextStyle sectionTitle(bool isDark) => GoogleFonts.outfit(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: textPrimary(isDark),
        letterSpacing: -0.2,
      );

  static TextStyle cardTitle(bool isDark) => GoogleFonts.outfit(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: textPrimary(isDark),
      );

  static TextStyle cardSubtitle(bool isDark) => GoogleFonts.outfit(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: textSecondary(isDark),
      );

  static TextStyle cardDate(bool isDark) => GoogleFonts.outfit(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: textMuted(isDark),
      );

  static TextStyle statusChipText(Color color) => GoogleFonts.outfit(
        fontSize: 10.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
        color: color,
      );

  static TextStyle statNumber(bool isDark) => GoogleFonts.outfit(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: textPrimary(isDark),
        height: 1.1,
      );

  static TextStyle statLabel(bool isDark) => GoogleFonts.outfit(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: textSecondary(isDark),
      );

  /// Maps raw job status string to a consistent color.
  static Color colorForStatus(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return statusCompleted;
      case 'in_progress':
      case 'in progress':
        return statusInProgress;
      case 'cancelled':
        return statusCancelled;
      case 'pending':
      default:
        return statusPending;
    }
  }

  /// Maps raw job status string to a human-friendly label.
  static String labelForStatus(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return 'Completed';
      case 'in_progress':
      case 'in progress':
        return 'In Progress';
      case 'cancelled':
        return 'Cancelled';
      case 'pending':
      default:
        return 'Pending';
    }
  }

  /// Maps service title keywords to a contextually relevant icon.
  static IconData iconForService(String serviceTitle) {
    final lower = serviceTitle.toLowerCase();
    if (lower.contains('tyre') || lower.contains('tire') || lower.contains('wheel')) {
      return Icons.tire_repair_rounded;
    }
    if (lower.contains('engine') || lower.contains('diagnostic')) {
      return Icons.engineering_rounded;
    }
    if (lower.contains('full service') || lower.contains('inspection')) {
      return Icons.checklist_rounded;
    }
    if (lower.contains('oil')) {
      return Icons.water_drop_rounded;
    }
    if (lower.contains('brake')) {
      return Icons.album_rounded;
    }
    if (lower.contains('wash') || lower.contains('clean')) {
      return Icons.local_car_wash_rounded;
    }
    return Icons.build_rounded;
  }
}
