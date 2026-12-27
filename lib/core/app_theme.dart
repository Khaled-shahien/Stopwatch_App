import 'package:material_ui/material_ui.dart';

/// Violet for the time, teal and orange for the fastest and slowest lap.
class AppTheme {
  const AppTheme._();

  static final ThemeData light = _theme(
    const ColorScheme.light(
      primary: Color(0xFF5A50E6),
      onPrimary: Colors.white,
      secondary: Color(0xFF00695C),
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFE2E2F2),
      onSecondaryContainer: Color(0xFF1B202D),
      tertiary: Color(0xFF9A4600),
      onTertiary: Colors.white,
      error: Color(0xFFC62F2F),
      onError: Colors.white,
      surface: Color(0xFFF6F6FC),
      onSurface: Color(0xFF1B202D),
      onSurfaceVariant: Color(0xFF565C70),
      outlineVariant: Color(0xFFDCDDEA),
    ),
  );

  static final ThemeData dark = _theme(
    const ColorScheme.dark(
      primary: Color(0xFF6C63FF),
      onPrimary: Colors.white,
      secondary: Color(0xFF03DAC6),
      onSecondary: Color(0xFF00201C),
      secondaryContainer: Color(0xFF353D54),
      onSecondaryContainer: Colors.white,
      tertiary: Color(0xFFFFB77C),
      onTertiary: Color(0xFF331A00),
      error: Color(0xFFD93A3A),
      onError: Colors.white,
      surface: Color(0xFF1B202D),
      onSurface: Colors.white,
      onSurfaceVariant: Color(0xFFBBBDC6),
      outlineVariant: Color(0xFF323747),
    ),
  );

  static ThemeData _theme(ColorScheme colors) => ThemeData(
    colorScheme: colors,
    scaffoldBackgroundColor: colors.surface,
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: colors.onSurface,
        minimumSize: const Size(48, 48),
      ),
    ),
  );
}
