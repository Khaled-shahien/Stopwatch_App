import 'package:material_ui/material_ui.dart';
import 'package:stopwatch_app/core/constants.dart';
import 'package:stopwatch_app/features/stopwatch/presentation/screens/stopwatch_screen.dart';

void main() {
  runApp(const StopwatchApp());
}

class StopwatchApp extends StatelessWidget {
  const StopwatchApp({super.key, this.stopwatch});

  /// Replaced in tests to control the time.
  final Stopwatch? stopwatch;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: const ColorScheme.dark(
          primary: AppColors.primary,
          onPrimary: Colors.white,
          secondary: AppColors.secondary,
          // Reset and lap stay quieter than the main button.
          secondaryContainer: AppColors.surface,
          onSecondaryContainer: Colors.white,
          error: AppColors.error,
          onError: Colors.white,
          surface: AppColors.background,
        ),
        scaffoldBackgroundColor: AppColors.background,
      ),
      home: StopwatchScreen(stopwatch: stopwatch),
    );
  }
}
