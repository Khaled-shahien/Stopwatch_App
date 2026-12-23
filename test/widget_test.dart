import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stopwatch_app/core/format_elapsed.dart';
import 'package:stopwatch_app/main.dart';

/// A stopwatch whose time only moves when the test says so.
class _FakeStopwatch implements Stopwatch {
  Duration time = Duration.zero;

  @override
  bool isRunning = false;

  @override
  Duration get elapsed => time;

  @override
  int get elapsedMilliseconds => time.inMilliseconds;

  @override
  int get elapsedMicroseconds => time.inMicroseconds;

  @override
  int get elapsedTicks => time.inMicroseconds;

  @override
  int get frequency => 1000000;

  @override
  void start() => isRunning = true;

  @override
  void stop() => isRunning = false;

  @override
  void reset() => time = Duration.zero;
}

const _frame = Duration(milliseconds: 40);

void main() {
  testWidgets('Stopwatch app starts correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const StopwatchApp());

    expect(find.byType(Scaffold), findsOneWidget);
    expect(find.text('STOPWATCH'), findsOneWidget);
    expect(find.text('00:00'), findsOneWidget);
  });

  testWidgets('starts, pauses, resumes and resets', (tester) async {
    final time = _FakeStopwatch();
    await tester.pumpWidget(StopwatchApp(stopwatch: time));

    IconButton button(IconData icon) =>
        tester.widget(find.widgetWithIcon(IconButton, icon));
    expect(button(Icons.refresh_rounded).onPressed, isNull);
    expect(button(Icons.flag_outlined).onPressed, isNull);

    await tester.tap(find.byTooltip('Start'));
    time.time = const Duration(seconds: 65, milliseconds: 430);
    await tester.pump(_frame);
    expect(find.text('01:05'), findsOneWidget);
    expect(find.text('43'), findsOneWidget);

    await tester.tap(find.byTooltip('Pause'));
    // Settles only if nothing keeps redrawing a paused stopwatch.
    await tester.pumpAndSettle();
    expect(find.text('01:05'), findsOneWidget);
    expect(time.isRunning, isFalse);

    await tester.tap(find.byTooltip('Start'));
    await tester.pump(_frame);
    await tester.tap(find.byTooltip('Pause'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Reset'));
    await tester.pumpAndSettle();
    expect(find.text('00:00'), findsOneWidget);
    expect(button(Icons.refresh_rounded).onPressed, isNull);
  });

  testWidgets('records laps, newest first, and reset clears them', (
    tester,
  ) async {
    final time = _FakeStopwatch();
    await tester.pumpWidget(StopwatchApp(stopwatch: time));
    await tester.tap(find.byTooltip('Start'));
    await tester.pump(_frame);

    time.time = const Duration(seconds: 10);
    await tester.tap(find.byTooltip('Lap'));
    await tester.pump(_frame);
    time.time = const Duration(seconds: 25, milliseconds: 500);
    await tester.tap(find.byTooltip('Lap'));
    await tester.pump(_frame);

    expect(find.text('+00:10.00'), findsOneWidget);
    expect(find.text('+00:15.50'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Lap 2')).dy,
      lessThan(tester.getTopLeft(find.text('Lap 1')).dy),
    );

    await tester.tap(find.byTooltip('Reset'));
    await tester.pump(_frame);
    expect(find.text('Lap 1'), findsNothing);
    await tester.tap(find.byTooltip('Pause'));
    await tester.pumpAndSettle();
  });

  for (final (name, size) in [
    ('a small phone', const Size(320, 480)),
    ('landscape', const Size(640, 320)),
    ('a tablet', const Size(1024, 1366)),
  ]) {
    testWidgets('fits $name with large text and laps', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      final time = _FakeStopwatch();
      await tester.pumpWidget(StopwatchApp(stopwatch: time));
      await tester.tap(find.byTooltip('Start'));
      time.time = const Duration(hours: 12, minutes: 34, seconds: 56);
      await tester.pump(_frame);
      await tester.tap(find.byTooltip('Lap'));
      await tester.pump(_frame);

      expect(tester.takeException(), isNull);
      expect(find.text('Lap 1').hitTestable(), findsOneWidget);
      await tester.tap(find.byTooltip('Pause'));
      await tester.pumpAndSettle();
    });
  }

  test('formats minutes, hours and hundredths', () {
    expect(formatElapsed(const Duration(milliseconds: 9)), '00:00.00');
    expect(formatElapsed(const Duration(milliseconds: 1239)), '00:01.23');
    expect(formatElapsed(const Duration(minutes: 59, seconds: 59)), '59:59.00');
    expect(formatElapsed(const Duration(hours: 1, seconds: 5)), '1:00:05.00');
  });
}
