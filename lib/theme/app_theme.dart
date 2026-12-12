import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Hướng thiết kế "bàn chấm bài": nền xám ấm màu giấy, teal #007979 là màu nhấn
// duy nhất, cam đất chỉ dùng cho cảnh báo. Bề mặt không có gradient hay glow,
// chiều sâu đến từ bậc nền và đường viền mảnh.
// Quy trình unslop của Damir Sokolovsky (@heydamir), CC BY 4.0.

class AppColors {
  // Trạng thái theme (false = sáng, true = tối)
  static bool isDark = false;

  // Màu thương hiệu
  static const Color teal = Color(0xFF007979);
  static const Color cyan = Color(0xFF24B1B1);
  static const Color cream = Color(0xFFFFE2AF);
  static const Color terracotta = Color(0xFFC2551F);

  // Bề mặt: một dải trung tính ngả ấm như giấy kiểm tra
  static Color get background => isDark ? const Color(0xFF161513) : const Color(0xFFF6F5F2);
  static Color get canvas => isDark ? const Color(0xFF12110F) : const Color(0xFFFBFAF8);
  static Color get card => isDark ? const Color(0xFF1C1A18) : const Color(0xFFFFFFFF);
  static Color get cardHover => isDark ? const Color(0xFF232120) : const Color(0xFFF2F0EC);
  static Color get elevated => isDark ? const Color(0xFF262421) : const Color(0xFFEFEDE8);
  static Color get modal => isDark ? const Color(0xFF1C1A18) : const Color(0xFFFFFFFF);

  // Màu nhấn teal: một sắc, đủ tương phản cho chữ trên cả hai nền
  static const Color mossPrimary = Color(0xFF007979);
  static Color get mossAccent => isDark ? const Color(0xFF3AA9A2) : const Color(0xFF007979);
  static Color get mossDeep => isDark ? const Color(0xFF262421) : const Color(0xFFEFEDE8);
  static Color get mossDark => isDark ? const Color(0xFF005A5A) : const Color(0xFF005858);
  static Color get mossLight => isDark ? const Color(0xFF3AA9A2) : const Color(0xFF007979);
  static const Color mossMint = Color(0xFFFFE2AF);
  // Không còn glow: giữ tên để code cũ vẫn chạy, nhưng trong suốt
  static Color get mossGlow => const Color(0x00000000);

  // Đường viền mảnh: màu chữ chính ở 8 đến 12%
  static Color get border => isDark ? const Color(0x1FEFE9DE) : const Color(0x1A1F1B16);
  static Color get borderLight => isDark ? const Color(0x14EFE9DE) : const Color(0x121F1B16);
  static const Color borderActive = Color(0xFF007979);

  // Ba vai trò chữ
  static Color get textPrimary => isDark ? const Color(0xFFEFE9DE) : const Color(0xFF1F1B16);
  static Color get textSecondary => isDark ? const Color(0xFFAAA398) : const Color(0xFF5E554A);
  static Color get textMuted => isDark ? const Color(0xFF8A847A) : const Color(0xFF7B7266);

  // Màu ngữ nghĩa, đã hạ độ rực để nằm trong bảng màu
  static const Color success = Color(0xFF15803D);
  static const Color warning = Color(0xFFC2551F);
  static const Color danger = Color(0xFFD64545);
  static const Color info = Color(0xFF007979);
  static const Color purple = Color(0xFF7B7266);
  static Color get gold => isDark ? const Color(0xFFE09A5F) : const Color(0xFFC2551F);

  // Gradient cũ giờ là màu phẳng (cùng một màu ở hai đầu), giữ tên để tương thích
  static LinearGradient _flat(Color c) => LinearGradient(colors: [c, c]);

  static LinearGradient get primaryGradient => _flat(mossPrimary);
  static LinearGradient get glowGradient => _flat(mossPrimary);
  static LinearGradient get warmGradient => _flat(terracotta);
  static LinearGradient get terracottaGradient => _flat(terracotta);
  static LinearGradient get heroGradient => _flat(card);
  static LinearGradient get cardGradient => _flat(card);

  // Font số liệu: chữ số đều nhau để cột điểm thẳng hàng
  static TextStyle mono({double size = 12, Color? color, FontWeight weight = FontWeight.w400}) =>
      GoogleFonts.jetBrainsMono(
        fontSize: size,
        color: color ?? textMuted,
        fontWeight: weight,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}

class AppTheme {
  static ThemeData get themeData => AppColors.isDark ? darkTheme : lightTheme;

  static ThemeData get lightTheme => _build(Brightness.light);
  static ThemeData get darkTheme => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final baseText = GoogleFonts.beVietnamProTextTheme(
      isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme,
    );

    final buttonShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(8));
    const buttonPadding = EdgeInsets.symmetric(horizontal: 16, vertical: 12);
    const buttonText = TextStyle(fontWeight: FontWeight.w500, fontSize: 14);

    final scheme = isDark
        ? ColorScheme.dark(
            primary: AppColors.mossAccent,
            onPrimary: AppColors.background,
            secondary: AppColors.mossAccent,
            tertiary: AppColors.gold,
            surface: AppColors.card,
            error: AppColors.danger,
          )
        : ColorScheme.light(
            primary: AppColors.mossPrimary,
            onPrimary: Colors.white,
            secondary: AppColors.mossPrimary,
            tertiary: AppColors.terracotta,
            surface: AppColors.card,
            error: AppColors.danger,
          );

    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: AppColors.border),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: AppColors.background,
      primaryColor: AppColors.mossAccent,
      canvasColor: AppColors.canvas,
      cardColor: AppColors.card,
      dividerColor: AppColors.border,
      colorScheme: scheme,
      splashFactory: NoSplash.splashFactory,
      textTheme: baseText.apply(
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
      ),
      dividerTheme: DividerThemeData(color: AppColors.border, thickness: 1),
      cardTheme: CardThemeData(
        color: AppColors.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: AppColors.border),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: AppColors.border),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.canvas,
        elevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.textPrimary,
        contentTextStyle: TextStyle(color: AppColors.background, fontSize: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: AppColors.textPrimary,
          borderRadius: BorderRadius.circular(6),
        ),
        textStyle: TextStyle(color: AppColors.background, fontSize: 12),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.card,
        hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 14),
        labelStyle: TextStyle(color: AppColors.textSecondary, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppColors.mossAccent, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.mossPrimary,
          foregroundColor: Colors.white,
          elevation: 0,
          shadowColor: Colors.transparent,
          padding: buttonPadding,
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.mossPrimary,
          foregroundColor: Colors.white,
          padding: buttonPadding,
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          backgroundColor: AppColors.card,
          side: BorderSide(color: AppColors.border),
          padding: buttonPadding,
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.mossAccent,
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.card,
        side: BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        labelStyle: TextStyle(color: AppColors.textSecondary, fontSize: 12),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.textPrimary,
        unselectedLabelColor: AppColors.textSecondary,
        indicatorColor: AppColors.mossAccent,
        dividerColor: AppColors.border,
        labelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w400, fontSize: 14),
      ),
    );
  }
}
