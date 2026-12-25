import 'package:material_ui/material_ui.dart';

class WaqtColors {
  // Light — Calm Alabaster & Deep Emerald
  static const Color lightBg = Color(0xFFF6F5F0);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE6E2D8);
  static const Color lightPrimary = Color(0xFF0E5A4C);
  static const Color lightPrimarySoft = Color(0xFFE6F1EE);
  static const Color lightGold = Color(0xFFB58336);
  static const Color lightText = Color(0xFF16201C);
  static const Color lightTextMuted = Color(0xFF5D6B65);

  // Dark — Deep Black & Luminous Emerald
  static const Color darkBg = Color(0xFF000000);
  static const Color darkSurface = Color(0xFF0D1412);
  static const Color darkBorder = Color(0xFF1B2723);
  static const Color darkPrimary = Color(0xFF2EC4A0);
  static const Color darkPrimarySoft = Color(0xFF0E2620);
  static const Color darkGold = Color(0xFFE0B462);
  static const Color darkText = Color(0xFFF1F5F3);
  static const Color darkTextMuted = Color(0xFF8EA199);
}

class WaqtTheme {
  static const String uiFont = 'HindSiliguri';
  static const String arabicFont = 'NotoNaskhArabic';

  static TextStyle arabicStyle({
    required double fontSize,
    double height = 1.9,
    FontWeight fontWeight = FontWeight.w500,
    Color? color,
  }) {
    return TextStyle(
      fontFamily: arabicFont,
      fontSize: fontSize,
      height: height,
      fontWeight: fontWeight,
      color: color,
    );
  }

  static ThemeData light() {
    const scheme = ColorScheme.light(
      primary: WaqtColors.lightPrimary,
      onPrimary: Colors.white,
      secondary: WaqtColors.lightGold,
      onSecondary: Colors.white,
      secondaryContainer: WaqtColors.lightPrimarySoft,
      onSecondaryContainer: WaqtColors.lightPrimary,
      surface: WaqtColors.lightSurface,
      onSurface: WaqtColors.lightText,
      outline: WaqtColors.lightBorder,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: uiFont,
      fontFamilyFallback: const [arabicFont],
      colorScheme: scheme,
      scaffoldBackgroundColor: WaqtColors.lightBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: WaqtColors.lightBg,
        foregroundColor: WaqtColors.lightText,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: WaqtColors.lightSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: WaqtColors.lightBorder),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: WaqtColors.lightPrimarySoft,
          selectedForegroundColor: WaqtColors.lightPrimary,
          foregroundColor: WaqtColors.lightTextMuted,
          side: const BorderSide(color: WaqtColors.lightBorder),
          visualDensity: VisualDensity.compact,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: WaqtColors.lightSurface,
        elevation: 0,
        indicatorColor: WaqtColors.lightPrimarySoft,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? WaqtColors.lightPrimary : WaqtColors.lightTextMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? WaqtColors.lightPrimary : WaqtColors.lightTextMuted,
          );
        }),
      ),
      dividerTheme: const DividerThemeData(
        color: WaqtColors.lightBorder,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: WaqtColors.lightText,
        contentTextStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  static ThemeData amoledDark() {
    const scheme = ColorScheme.dark(
      primary: WaqtColors.darkPrimary,
      onPrimary: Color(0xFF00211A),
      secondary: WaqtColors.darkGold,
      onSecondary: Color(0xFF241800),
      secondaryContainer: WaqtColors.darkPrimarySoft,
      onSecondaryContainer: WaqtColors.darkPrimary,
      surface: WaqtColors.darkSurface,
      onSurface: WaqtColors.darkText,
      outline: WaqtColors.darkBorder,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: uiFont,
      fontFamilyFallback: const [arabicFont],
      colorScheme: scheme,
      scaffoldBackgroundColor: WaqtColors.darkBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: WaqtColors.darkBg,
        foregroundColor: WaqtColors.darkText,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: WaqtColors.darkSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: WaqtColors.darkBorder),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: WaqtColors.darkPrimarySoft,
          selectedForegroundColor: WaqtColors.darkPrimary,
          foregroundColor: WaqtColors.darkTextMuted,
          side: const BorderSide(color: WaqtColors.darkBorder),
          visualDensity: VisualDensity.compact,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFF060A09),
        elevation: 0,
        indicatorColor: WaqtColors.darkPrimarySoft,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? WaqtColors.darkPrimary : WaqtColors.darkTextMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? WaqtColors.darkPrimary : WaqtColors.darkTextMuted,
          );
        }),
      ),
      dividerTheme: const DividerThemeData(
        color: WaqtColors.darkBorder,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF16231E),
        contentTextStyle: const TextStyle(color: WaqtColors.darkText),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: WaqtColors.darkBorder),
        ),
      ),
    );
  }
}
