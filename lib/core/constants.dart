import 'package:material_ui/material_ui.dart';

class AppConstants {
  const AppConstants._();

  static const String appName = 'Modern Stopwatch';

  /// How often the running time is redrawn.
  static const Duration refreshInterval = Duration(milliseconds: 30);
  static const Duration animationDuration = Duration(milliseconds: 300);
}

class AppColors {
  const AppColors._();

  static const primary = Color(0xFF6C63FF);
  static const secondary = Color(0xFF03DAC6);
  static const error = Color(0xFFD93A3A);
  static const background = Color(0xFF1B202D);
  static const surface = Color(0xFF353D54);
  static const textMuted = Color(0xB3FFFFFF);
}
