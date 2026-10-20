import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // ===========================================================================
  // 4 MÀU CHỦ ĐẠO TỪ BẢNG MÀU THIẾT KẾ CỦA BẠN:
  // 1. #007979 (rgb 0, 121, 121)   - Deep Teal / Dark Cyan
  // 2. #24B1B1 (rgb 36, 177, 177)  - Bright Teal / Cyan Accent
  // 3. #FFE2AF (rgb 255, 226, 175) - Warm Cream / Sand
  // 4. #E37434 (rgb 227, 116, 52)  - Terracotta / Coral Orange
  // ===========================================================================

  static const Color teal = Color(0xFF007979);         // #007979
  static const Color cyan = Color(0xFF24B1B1);         // #24B1B1
  static const Color cream = Color(0xFFFFE2AF);        // #FFE2AF
  static const Color terracotta = Color(0xFFE37434);   // #E37434

  // Deep Teal Obsidian Backgrounds (Nền đen ánh lục lam sang trọng)
  static const Color background = Color(0xFF071414);
  static const Color canvas = Color(0xFF0C1B1B);
  static const Color card = Color(0xFF102323);
  static const Color cardHover = Color(0xFF152D2D);
  static const Color elevated = Color(0xFF1B3838);
  static const Color modal = Color(0xFF0D1E1E);

  // Teal & Cyan Primary Accents (Ánh xạ tương thích cho toàn bộ màn hình)
  static const Color mossDeep = Color(0xFF004343);
  static const Color mossDark = Color(0xFF005A5A);
  static const Color mossPrimary = Color(0xFF007979);   // #007979
  static const Color mossAccent = Color(0xFF24B1B1);    // #24B1B1
  static const Color mossLight = Color(0xFF5ED4D4);
  static const Color mossMint = Color(0xFFFFE2AF);     // #FFE2AF (Warm Cream)
  static const Color mossGlow = Color(0x3324B1B1);

  // Borders & Dividers
  static const Color border = Color(0xFF193A3A);
  static const Color borderLight = Color(0xFF224B4B);
  static const Color borderActive = Color(0xFF24B1B1);

  // Text Colors (Nền tối chữ sáng với độ tương phản sắc nét)
  static const Color textPrimary = Color(0xFFF6FAF9);
  static const Color textSecondary = Color(0xFFA2B7B6);
  static const Color textMuted = Color(0xFF6E8887);

  // Status Colors (Tích hợp Terracotta và Cream)
  static const Color success = Color(0xFF24B1B1);      // #24B1B1
  static const Color warning = Color(0xFFE37434);      // #E37434
  static const Color danger = Color(0xFFEF4444);
  static const Color info = Color(0xFF38BDF8);
  static const Color purple = Color(0xFFA855F7);
  static const Color gold = Color(0xFFFFE2AF);         // #FFE2AF

  // Gradients mang phong cách Teal & Terracotta đẳng cấp
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF007979), Color(0xFF005858)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient glowGradient = LinearGradient(
    colors: [Color(0xFF24B1B1), Color(0xFF007979)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient warmGradient = LinearGradient(
    colors: [Color(0xFFE37434), Color(0xFFFFE2AF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient terracottaGradient = LinearGradient(
    colors: [Color(0xFFE37434), Color(0xFFEA864C)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0xFF102323), Color(0xFF071414)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF132B2B), Color(0xFF0D1E1E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class AppTheme {
  static ThemeData get darkTheme {
    final baseText = GoogleFonts.plusJakartaSansTextTheme();

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      primaryColor: AppColors.mossAccent,
      canvasColor: AppColors.canvas,
      cardColor: AppColors.card,
      dividerColor: AppColors.border,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.mossAccent,
        onPrimary: AppColors.background,
        secondary: AppColors.cream,
        tertiary: AppColors.terracotta,
        surface: AppColors.card,
        background: AppColors.background,
        error: AppColors.danger,
      ),
      textTheme: baseText.apply(
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
      ),
      cardTheme: CardThemeData(
        color: AppColors.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.border, width: 1.2),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.canvas,
        hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 13.5),
        labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 13.5),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.mossAccent, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.mossPrimary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          side: const BorderSide(color: AppColors.borderLight, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.canvas,
        disabledColor: AppColors.border,
        selectedColor: AppColors.mossDark,
        secondarySelectedColor: AppColors.mossPrimary,
        labelStyle: const TextStyle(color: AppColors.textPrimary, fontSize: 12),
        secondaryLabelStyle: const TextStyle(color: AppColors.mossAccent),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
    );
  }
}
