import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // ===========================================================================
  // BẢNG MÀU THIẾT KẾ:
  // 1. #007979 - Deep Teal (Lục lam đậm)
  // 2. #24B1B1 - Bright Cyan (Ngọc lam phát sáng)
  // 3. #FFE2AF - Warm Cream (Vàng kem cát ấm)
  // 4. #E37434 - Terracotta (Cam đất san hô)
  // ===========================================================================

  // Trạng thái Theme (false = Giao diện Sáng Tươi Tắn, true = Giao diện Tối)
  static bool isDark = false;

  // 4 Màu gốc chuẩn thiết kế
  static const Color teal = Color(0xFF007979);         // #007979
  static const Color cyan = Color(0xFF24B1B1);         // #24B1B1
  static const Color cream = Color(0xFFFFE2AF);        // #FFE2AF
  static const Color terracotta = Color(0xFFE37434);   // #E37434

  // Nền (Sáng: Trắng ánh ngọc lam tinh khiết | Tối: Obsidian Deep Teal)
  static Color get background => isDark ? const Color(0xFF071414) : const Color(0xFFF2F7F7);
  static Color get canvas => isDark ? const Color(0xFF0C1B1B) : const Color(0xFFFFFFFF);
  static Color get card => isDark ? const Color(0xFF102323) : const Color(0xFFFFFFFF);
  static Color get cardHover => isDark ? const Color(0xFF152D2D) : const Color(0xFFEAF5F5);
  static Color get elevated => isDark ? const Color(0xFF1B3838) : const Color(0xFFE3F0F0);
  static Color get modal => isDark ? const Color(0xFF0D1E1E) : const Color(0xFFFFFFFF);

  // Teal & Cyan Primary Accents
  static const Color mossPrimary = Color(0xFF007979);   // #007979 Deep Teal
  static const Color mossAccent = Color(0xFF24B1B1);    // #24B1B1 Bright Cyan
  static Color get mossDeep => isDark ? const Color(0xFF004343) : const Color(0xFFE0F4F4);
  static Color get mossDark => isDark ? const Color(0xFF005A5A) : const Color(0xFF005858);
  static Color get mossLight => isDark ? const Color(0xFF5ED4D4) : const Color(0xFF007979);
  static const Color mossMint = Color(0xFFFFE2AF);      // #FFE2AF (Warm Cream)
  static Color get mossGlow => isDark ? const Color(0x3324B1B1) : const Color(0x22007979);

  // Đường viền
  static Color get border => isDark ? const Color(0xFF193A3A) : const Color(0xFFD2E6E5);
  static Color get borderLight => isDark ? const Color(0xFF224B4B) : const Color(0xFFE2EEEE);
  static const Color borderActive = Color(0xFF24B1B1);

  // Màu chữ (Tương phản cao: Sáng đọc siêu nét, Tối không bị chói)
  static Color get textPrimary => isDark ? const Color(0xFFF6FAF9) : const Color(0xFF0A2424);
  static Color get textSecondary => isDark ? const Color(0xFFA2B7B6) : const Color(0xFF3B5958);
  static Color get textMuted => isDark ? const Color(0xFF6E8887) : const Color(0xFF678584);

  // Status & Brand
  static const Color success = Color(0xFF007979);
  static const Color warning = Color(0xFFE37434);      // #E37434
  static const Color danger = Color(0xFFEF4444);
  static const Color info = Color(0xFF24B1B1);         // #24B1B1
  static const Color purple = Color(0xFFA855F7);
  static Color get gold => isDark ? const Color(0xFFFFE2AF) : const Color(0xFFE37434);

  // Gradients mang phong cách Teal & Terracotta
  static LinearGradient get primaryGradient => isDark
      ? const LinearGradient(colors: [Color(0xFF007979), Color(0xFF005858)], begin: Alignment.topLeft, end: Alignment.bottomRight)
      : const LinearGradient(colors: [Color(0xFF007979), Color(0xFF24B1B1)], begin: Alignment.topLeft, end: Alignment.bottomRight);

  static LinearGradient get glowGradient => const LinearGradient(
    colors: [Color(0xFF24B1B1), Color(0xFF007979)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient get warmGradient => const LinearGradient(
    colors: [Color(0xFFE37434), Color(0xFFFFE2AF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient get terracottaGradient => const LinearGradient(
    colors: [Color(0xFFE37434), Color(0xFFEA864C)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient get heroGradient => isDark
      ? const LinearGradient(colors: [Color(0xFF102323), Color(0xFF071414)], begin: Alignment.topCenter, end: Alignment.bottomCenter)
      : const LinearGradient(colors: [Color(0xFFE2F3F2), Color(0xFFF2F7F7)], begin: Alignment.topCenter, end: Alignment.bottomCenter);

  static LinearGradient get cardGradient => isDark
      ? const LinearGradient(colors: [Color(0xFF132B2B), Color(0xFF0D1E1E)], begin: Alignment.topLeft, end: Alignment.bottomRight)
      : const LinearGradient(colors: [Color(0xFFFFFFFF), Color(0xFFF7FCFC)], begin: Alignment.topLeft, end: Alignment.bottomRight);
}

class AppTheme {
  static ThemeData get themeData => AppColors.isDark ? darkTheme : lightTheme;

  static ThemeData get lightTheme {
    final baseText = GoogleFonts.plusJakartaSansTextTheme();

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.background,
      primaryColor: AppColors.mossPrimary,
      canvasColor: AppColors.canvas,
      cardColor: AppColors.card,
      dividerColor: AppColors.border,
      colorScheme: ColorScheme.light(
        primary: AppColors.mossPrimary,
        onPrimary: Colors.white,
        secondary: AppColors.terracotta,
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
          side: BorderSide(color: AppColors.border, width: 1.2),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.canvas,
        elevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.cardHover,
        hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 13.5),
        labelStyle: TextStyle(color: AppColors.textSecondary, fontSize: 13.5),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: AppColors.mossPrimary, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.mossPrimary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          side: BorderSide(color: AppColors.border, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
        ),
      ),
    );
  }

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
      colorScheme: ColorScheme.dark(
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
          side: BorderSide(color: AppColors.border, width: 1.2),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.canvas,
        hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 13.5),
        labelStyle: TextStyle(color: AppColors.textSecondary, fontSize: 13.5),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: AppColors.mossAccent, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.mossPrimary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          side: BorderSide(color: AppColors.borderLight, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
        ),
      ),
    );
  }
}
