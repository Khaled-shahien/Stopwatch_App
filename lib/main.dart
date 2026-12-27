import 'package:material_ui/material_ui.dart';
import 'package:stopwatch_app/core/app_theme.dart';
import 'package:stopwatch_app/core/constants.dart';
import 'package:stopwatch_app/features/stopwatch/data/session_store.dart';
import 'package:stopwatch_app/features/stopwatch/domain/session.dart';
import 'package:stopwatch_app/features/stopwatch/presentation/screens/stopwatch_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const store = SessionStore();
  // The first frame already shows the right time.
  runApp(StopwatchApp(store: store, session: await store.load()));
}

class StopwatchApp extends StatelessWidget {
  const StopwatchApp({
    super.key,
    this.store = const SessionStore(),
    this.session = const Session(),
  });

  final SessionStore store;

  /// The measurement to go on with.
  final Session session;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: StopwatchScreen(store: store, session: session),
    );
  }
}
