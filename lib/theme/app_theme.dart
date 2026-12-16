import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/press_effect.dart';

// Hướng thiết kế "bàn chấm bài": nền xám ấm màu giấy, đỏ gạch #A63D2B (mực đỏ của
// giáo viên) là màu nhấn duy nhất, chỉ dùng cho hành động và mục đang chọn.
// Đúng/đạt là xanh lá (positive), sai/lỗi là đỏ hồng (danger), cảnh báo là vàng đất. Bề mặt không có gradient hay glow,
// chiều sâu đến từ bậc nền và đường viền mảnh.
// Quy trình unslop của Damir Sokolovsky (@heydamir), CC BY 4.0.

class AppColors {
  // Trạng thái theme (false = sáng, true = tối)
  static bool isDark = false;

  // Nền nhạt cho nhãn cảnh báo
  static const Color cream = Color(0xFFFBF0D3);

  // Bề mặt: một dải trung tính ngả ấm như giấy kiểm tra
  static Color get background => isDark ? const Color(0xFF161513) : const Color(0xFFF6F5F2);
  static Color get canvas => isDark ? const Color(0xFF12110F) : const Color(0xFFFBFAF8);
  static Color get card => isDark ? const Color(0xFF1C1A18) : const Color(0xFFFFFFFF);
  static Color get cardHover => isDark ? const Color(0xFF232120) : const Color(0xFFF2F0EC);
  static Color get elevated => isDark ? const Color(0xFF262421) : const Color(0xFFEFEDE8);
  static Color get modal => isDark ? const Color(0xFF1C1A18) : const Color(0xFFFFFFFF);

  // Màu nhấn đỏ gạch: một sắc, đủ tương phản cho chữ trên cả hai nền
  static const Color mossPrimary = Color(0xFFA63D2B);
  static Color get mossAccent => isDark ? const Color(0xFFE58A76) : const Color(0xFFA63D2B);
  static Color get mossDeep => isDark ? const Color(0xFF262421) : const Color(0xFFEFEDE8);
  static Color get mossDark => isDark ? const Color(0xFF7E2E20) : const Color(0xFF7E2E20);
  static Color get mossLight => isDark ? const Color(0xFFE58A76) : const Color(0xFFA63D2B);
  // Không còn glow: giữ tên để code cũ vẫn chạy, nhưng trong suốt
  static Color get mossGlow => const Color(0x00000000);

  // Đường viền mảnh: màu chữ chính ở 8 đến 12%
  static Color get border => isDark ? const Color(0x1FEFE9DE) : const Color(0x1A1F1B16);
  static Color get borderLight => isDark ? const Color(0x14EFE9DE) : const Color(0x121F1B16);
  static const Color borderActive = Color(0xFFA63D2B);

  // Ba vai trò chữ
  static Color get textPrimary => isDark ? const Color(0xFFEFE9DE) : const Color(0xFF1F1B16);
  static Color get textSecondary => isDark ? const Color(0xFFAAA398) : const Color(0xFF5E554A);
  static Color get textMuted => isDark ? const Color(0xFF8A847A) : const Color(0xFF7B7266);

  // Màu ngữ nghĩa, đã hạ độ rực để nằm trong bảng màu
  static Color get positive => isDark ? const Color(0xFF5DBB82) : const Color(0xFF147034);
  static Color get success => positive;
  static Color get warning => isDark ? const Color(0xFFDDB04F) : const Color(0xFF8F5B06);
  static Color get danger => isDark ? const Color(0xFFF07A8F) : const Color(0xFFC9234A);
  // Mức dễ nhất của câu hỏi, chỉ dùng để phân biệt độ khó
  static Color get easy => isDark ? const Color(0xFF3AA9A2) : const Color(0xFF007979);
  static Color get chartNeutral => isDark ? const Color(0xFF5C564D) : const Color(0xFFCBC4B8);
  static const Color purple = Color(0xFF7B7266);
  static Color get gold => isDark ? const Color(0xFFDDB04F) : const Color(0xFF8F5B06);

  // Gradient cũ giờ là màu phẳng (cùng một màu ở hai đầu), giữ tên để tương thích
  static LinearGradient _flat(Color c) => LinearGradient(colors: [c, c]);

  static LinearGradient get primaryGradient => _flat(mossPrimary);
  static LinearGradient get glowGradient => _flat(mossPrimary);
  static LinearGradient get warmGradient => _flat(warning);
  static LinearGradient get terracottaGradient => _flat(warning);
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

  // google_fonts nạp mỗi độ đậm thành một họ riêng, nên style của nút, tab, ô nhập
  // phải tự khai báo font, không thì rơi về Roboto
  static TextStyle _font(double size, {Color? color, FontWeight weight = FontWeight.w400}) =>
      GoogleFonts.beVietnamPro(fontSize: size, color: color, fontWeight: weight, letterSpacing: 0);

  /// Gắn font của app cho style mà widget không tự kế thừa (dropdown, textStyle của nút).
  static TextStyle withFont(TextStyle style) =>
      GoogleFonts.beVietnamPro(textStyle: style, letterSpacing: 0);

  // Material giãn chữ mặc định tới 0.5px, làm tiếng Việt có dấu bị rời
  static TextTheme _noTracking(TextTheme t) => t.copyWith(
        displayLarge: t.displayLarge?.copyWith(letterSpacing: 0),
        displayMedium: t.displayMedium?.copyWith(letterSpacing: 0),
        displaySmall: t.displaySmall?.copyWith(letterSpacing: 0),
        headlineLarge: t.headlineLarge?.copyWith(letterSpacing: 0),
        headlineMedium: t.headlineMedium?.copyWith(letterSpacing: 0),
        headlineSmall: t.headlineSmall?.copyWith(letterSpacing: 0),
        titleLarge: t.titleLarge?.copyWith(letterSpacing: 0),
        titleMedium: t.titleMedium?.copyWith(letterSpacing: 0),
        titleSmall: t.titleSmall?.copyWith(letterSpacing: 0),
        bodyLarge: t.bodyLarge?.copyWith(letterSpacing: 0),
        bodyMedium: t.bodyMedium?.copyWith(letterSpacing: 0),
        bodySmall: t.bodySmall?.copyWith(letterSpacing: 0),
        labelLarge: t.labelLarge?.copyWith(letterSpacing: 0),
        labelMedium: t.labelMedium?.copyWith(letterSpacing: 0),
        labelSmall: t.labelSmall?.copyWith(letterSpacing: 0),
      );

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final baseText = _noTracking(GoogleFonts.beVietnamProTextTheme(
      isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme,
    ));

    final buttonShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(8));
    const buttonPadding = EdgeInsets.symmetric(horizontal: 16, vertical: 8);
    const buttonSize = Size(64, 40);
    final buttonText = _font(14, weight: FontWeight.w500);

    final scheme = isDark
        ? ColorScheme.dark(
            primary: AppColors.mossAccent,
            onPrimary: AppColors.background,
            secondary: AppColors.mossAccent,
            onSecondary: AppColors.background,
            tertiary: AppColors.gold,
            surface: AppColors.card,
            error: AppColors.danger,
          )
        : ColorScheme.light(
            primary: AppColors.mossPrimary,
            onPrimary: Colors.white,
            secondary: AppColors.mossPrimary,
            onSecondary: Colors.white,
            tertiary: AppColors.warning,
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
      // Ấn vào thì loang màu; phần nhún nằm ở PressEffect
      splashFactory: const StrongRipple(),
      splashColor: AppColors.mossAccent.withValues(alpha: 0.16),
      highlightColor: Colors.transparent,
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
        backgroundColor: AppColors.elevated,
        contentTextStyle: _font(14, color: AppColors.textPrimary),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: AppColors.border),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: AppColors.textPrimary,
          borderRadius: BorderRadius.circular(6),
        ),
        textStyle: _font(12, color: AppColors.background),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.card,
        hintStyle: _font(14, color: AppColors.textMuted),
        labelStyle: _font(14, color: AppColors.textSecondary),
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
          minimumSize: buttonSize,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.standard,
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.mossPrimary,
          foregroundColor: Colors.white,
          padding: buttonPadding,
          minimumSize: buttonSize,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.standard,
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
          minimumSize: buttonSize,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.standard,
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
        labelStyle: _font(12, color: AppColors.textSecondary),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.textPrimary,
        unselectedLabelColor: AppColors.textSecondary,
        indicatorColor: AppColors.mossAccent,
        dividerColor: AppColors.border,
        labelStyle: _font(14, weight: FontWeight.w500),
        unselectedLabelStyle: _font(14),
      ),
    );
  }
}
