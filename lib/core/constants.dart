import 'package:material_ui/material_ui.dart';

class AppConstants {
  static const String appName = 'Modern Stopwatch';

  static const int millisecondsPerSecond = 1000;
  static const int secondsPerMinute = 60;
  static const int millisecondsPerHundredth = 10;

  static const double defaultPadding = 16.0;
  static const double defaultMargin = 16.0;
  static const double defaultBorderRadius = 8.0;

  static const Duration defaultAnimationDuration = Duration(milliseconds: 300);
}

class AppColors {
  static const primary = Color(0xFF6C63FF);
  static const secondary = Color(0xFF03DAC6);
  static const error = Color(0xFFFF5252);
  static const background = Color(0xFF1B202D);
  static const surface = Color(0xFF232838);
  static const onSurface = Color(0xFFE0E0E0);
  static const onBackground = Color(0xFFFFFFFF);
}
