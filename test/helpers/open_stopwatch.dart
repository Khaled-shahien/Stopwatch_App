import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stopwatch_app/features/stopwatch/data/clock.dart';
import 'package:stopwatch_app/features/stopwatch/data/session_store.dart';
import 'package:stopwatch_app/main.dart';

/// A phone whose time only moves when the test says so.
class FakeClock implements Clock {
  Duration sinceStart = const Duration(hours: 5);
  DateTime time = DateTime(2026, 12, 27, 9);

  @override
  Duration uptime() => sinceStart;

  @override
  DateTime now() => time;

  /// `null` as on a phone that does not tell.
  String? boot;

  @override
  String? bootId() => boot;

  void pass(Duration duration) {
    sinceStart += duration;
    time = time.add(duration);
  }

  /// The phone is off for [duration] and starts again.
  void restart(Duration duration) {
    time = time.add(duration);
    sinceStart = const Duration(seconds: 20);
    if (boot != null) boot = '$boot again';
  }
}

/// Opens the app, and does what a person does in it.
class App {
  App._(this.tester, this.clock) : store = SessionStore(clock: clock);

  final WidgetTester tester;
  final FakeClock clock;
  final SessionStore store;

  static Future<App> open(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    double textScale = 1,
    Brightness brightness = Brightness.light,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    tester.platformDispatcher
      ..textScaleFactorTestValue = textScale
      ..platformBrightnessTestValue = brightness;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    SharedPreferences.setMockInitialValues({});

    final app = App._(tester, FakeClock());
    await app.show();
    return app;
  }

  /// Shows the app as `main` does.
  Future<void> show() async {
    final session = await store.load();
    await tester.pumpWidget(StopwatchApp(store: store, session: session));
    await tester.pump();
  }

  /// Closes the app and opens it again after [meanwhile].
  Future<void> reopen(void Function() meanwhile) async {
    await tester.pumpWidget(const SizedBox());
    meanwhile();
    await show();
  }

  Future<void> pass(Duration duration) async {
    clock.pass(duration);
    await frame();
  }

  Future<void> frame() => tester.pump(const Duration(milliseconds: 400));

  Future<void> press(String button) async {
    await tester.tap(find.byTooltip(button));
    await frame();
    await frame();
  }

  Future<void> tap(String text) async {
    await tester.tap(find.text(text));
    await frame();
    await frame();
  }

  /// The time on the dial, as a screen reader hears it.
  String get time => tester
      .getSemantics(find.bySemanticsLabel(RegExp(r'^(Running|Elapsed time)$')))
      .value;

  bool isEnabled(String button) =>
      tester
          .widget<IconButton>(
            find.ancestor(
              of: find.byTooltip(button),
              matching: find.byType(IconButton),
            ),
          )
          .onPressed !=
      null;

  /// The laps from top to bottom.
  List<String> get laps => [
    for (final text in tester.widgetList<Text>(
      find.descendant(of: find.byType(ListView), matching: find.byType(Text)),
    ))
      text.data ?? text.textSpan!.toPlainText(),
  ];
}
