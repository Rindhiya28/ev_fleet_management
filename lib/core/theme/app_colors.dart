import 'package:flutter/material.dart';

class AppColors {
  // Primary brand colors - EV Blue theme (light)
  static const Color primary = Color(0xFF1A6BFF);
  static const Color primaryDark = Color(0xFF0A4FCC);
  static const Color primaryLight = Color(0xFF4D8EFF);
  static const Color primarySurface = Color(0xFFE8F0FF);

  // Accent colors
  static const Color accent = Color(0xFF00B4D8);
  static const Color accentGreen = Color(0xFF00C853);
  static const Color accentOrange = Color(0xFFFF6B35);

  // Background colors — WHITE THEME
  static const Color bgDark = Color(0xFFFFFFFF);       // main background = white
  static const Color bgMedium = Color(0xFFF5F7FF);     // slightly off-white
  static const Color bgLight = Color(0xFFEEF2FF);      // light blue tint
  static const Color bgCard = Color(0xFFFFFFFF);       // white cards
  static const Color bgCardLight = Color(0xFFF0F4FF);  // hover card

  // Surface colors
  static const Color surface = Color(0xFFE8EDFF);
  static const Color surfaceLight = Color(0xFFF8FAFF);
  static const Color surfaceWhite = Color(0xFFFFFFFF);

  // Text colors (dark for white background)
  static const Color textPrimary = Color(0xFF0D1B2A);
  static const Color textSecondary = Color(0xFF3D5066);
  static const Color textMuted = Color(0xFF8A9BB0);
  static const Color textDark = Color(0xFF0D1B2A);
  static const Color textDarkSecondary = Color(0xFF37474F);

  // Status colors
  static const Color success = Color(0xFF00C853);
  static const Color warning = Color(0xFFFFB300);
  static const Color error = Color(0xFFFF1744);
  static const Color info = Color(0xFF0091EA);

  // Gradient colors
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFEEF2FF), Color(0xFFE0EAFF), Color(0xFFD5E3FF)],
  );

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1A6BFF), Color(0xFF00B4D8)],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFFFFF), Color(0xFFF5F7FF)],
  );

  static const LinearGradient greenGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF00C853), Color(0xFF00B4D8)],
  );

  // Border colors
  static const Color borderColor = Color(0xFFDDE3F0);
  static const Color borderLight = Color(0xFFE8EDF8);

  // Overlay
  static Color overlayDark = Colors.black.withOpacity(0.08);

  // Section backgrounds
  static const Color sectionAlt = Color(0xFFF5F7FF);
  static const Color sectionWhite = Color(0xFFFFFFFF);
}
