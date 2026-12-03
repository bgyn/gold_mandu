import 'package:material_ui/material_ui.dart';

/// Palette lifted from the GoldMandu website.
abstract final class GoldColors {
  static const Color accent = Color(0xFF6B5A1E);
  static const Color ink = Color(0xFF111111);
  static const Color bodyText = Color(0xFF363636);
  static const Color muted = Color(0xFF555555);
  static const Color line = Color(0xFF111111);
  static const Color hairline = Color(0xFFDBDBDB);
  static const Color tableHead = Color(0xFFDDDDDD);
  static const Color surfaceAlt = Color(0xFFF7F7F7);
  static const Color up = Color(0xFF0B5D1E);
  static const Color down = Color(0xFF8B1A1A);
}

abstract final class GoldTheme {
  static ThemeData build() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: Colors.white,
      fontFamily: 'Georgia',
      fontFamilyFallback: const ['Times New Roman', 'Noto Serif', 'serif'],
      colorScheme: ColorScheme.fromSeed(
        seedColor: GoldColors.accent,
        primary: GoldColors.accent,
        surface: Colors.white,
        brightness: Brightness.light,
      ),
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        bodyColor: GoldColors.bodyText,
        displayColor: GoldColors.ink,
      ),
      dividerTheme: const DividerThemeData(
        color: GoldColors.hairline,
        thickness: 1,
        space: 1,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: GoldColors.accent,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? Colors.white
              : Colors.white,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? GoldColors.accent
              : GoldColors.hairline,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? GoldColors.accent
              : GoldColors.muted,
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: GoldColors.ink,
        contentTextStyle: TextStyle(
          color: Colors.white,
          fontFamily: 'Arial',
          fontFamilyFallback: ['Helvetica', 'Roboto', 'sans-serif'],
          fontSize: 13,
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
