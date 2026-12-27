import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/open_stopwatch.dart';

const _second = Duration(seconds: 1);

void main() {
  testWidgets('starts, pauses, goes on and resets', (tester) async {
    final app = await App.open(tester);
    expect(find.text('STOPWATCH'), findsOneWidget);
    expect(app.time, '00:00.00');
    expect(app.isEnabled('Reset'), isFalse);
    expect(app.isEnabled('Lap'), isFalse);

    await app.press('Start');
    await app.pass(const Duration(seconds: 65, milliseconds: 430));
    expect(app.time, '01:05.43');
    expect(find.text('01:05'), findsOneWidget);
    expect(find.text('43'), findsOneWidget);

    await app.press('Pause');
    await app.pass(const Duration(minutes: 10));
    // Settles only if nothing keeps redrawing a paused stopwatch.
    await tester.pumpAndSettle();
    expect(app.time, '01:05.43');
    expect(app.isEnabled('Lap'), isFalse);

    await app.press('Start');
    await app.pass(_second);
    expect(app.time, '01:06.43');
    await app.press('Pause');

    await app.press('Reset');
    await tester.pumpAndSettle();
    expect(app.time, '00:00.00');
    expect(app.isEnabled('Reset'), isFalse);
  });

  testWidgets('counts exactly to the moment of the tap', (tester) async {
    final app = await App.open(tester);
    await app.press('Start');
    // The last frame is older than the tap.
    app.clock.pass(const Duration(milliseconds: 1230));
    await app.press('Pause');
    expect(app.time, '00:01.23');
  });

  group('laps', () {
    testWidgets('are listed newest first, with the one that is going on', (
      tester,
    ) async {
      final app = await App.open(tester);
      await app.press('Start');
      await app.pass(_second * 10);
      await app.press('Lap');
      expect(app.laps, ['Lap 2', '00:00.00', 'Lap 1', '00:10.00', '00:10.00']);

      await app.pass(const Duration(seconds: 15, milliseconds: 500));
      await app.press('Lap');
      await app.pass(_second * 3);
      expect(app.laps, [
        'Lap 3',
        '00:03.00',
        'Lap 2  Slowest',
        '00:15.50',
        '00:25.50',
        'Lap 1  Fastest',
        '00:10.00',
        '00:10.00',
      ]);
    });

    testWidgets('of the same time are neither fastest nor slowest', (
      tester,
    ) async {
      final app = await App.open(tester);
      await app.press('Start');
      for (var i = 0; i < 3; i++) {
        await app.pass(_second * 10);
        await app.press('Lap');
      }
      expect(find.textContaining('est'), findsNothing);
    });

    testWidgets('can be copied', (tester) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String;
          }
          return null;
        },
      );
      final app = await App.open(tester);
      await app.press('Start');
      await app.pass(_second * 10);
      await app.press('Lap');
      await app.pass(const Duration(minutes: 61));
      await app.press('Lap');
      await app.press('Copy laps');
      expect(
        copied,
        'Lap 1: 00:10.00 (total 00:10.00)\n'
        'Lap 2: 1:01:00.00 (total 1:01:10.00)',
      );
      expect(find.text('Laps copied'), findsOneWidget);
      // The message leaves the controls free.
      final message = tester.getRect(find.text('Laps copied')).inflate(8);
      for (final button in ['Reset', 'Pause', 'Lap']) {
        final control = tester.getRect(find.byTooltip(button));
        expect(message.overlaps(control), isFalse, reason: button);
      }
      await app.press('Pause');
      expect(find.byTooltip('Start'), findsOneWidget);
    });

    testWidgets('are read out when they are recorded', (tester) async {
      final app = await App.open(tester);
      await app.press('Start');
      for (var i = 0; i < 2; i++) {
        await app.pass(_second * 10);
        await app.press('Lap');
      }
      expect(
        tester.getSemantics(find.text('Lap 2')),
        isSemantics(
          isLiveRegion: true,
          label: 'Lap 2\n00:10.00\ntotal 00:20.00',
        ),
      );
      for (final other in ['Lap 1', 'Lap 3']) {
        expect(
          tester.getSemantics(find.text(other)),
          isSemantics(isLiveRegion: false),
        );
      }
    });

    testWidgets('come into view when they are recorded', (tester) async {
      final app = await App.open(tester);
      await app.press('Start');
      for (var i = 0; i < 20; i++) {
        await app.pass(_second);
        await app.press('Lap');
      }
      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await app.frame();
      expect(find.text('Lap 20').hitTestable(), findsNothing);
      await app.pass(_second);
      await app.press('Lap');
      expect(find.text('Lap 21').hitTestable(), findsOneWidget);
    });
  });

  group('reset', () {
    testWidgets('can be undone, with time and laps', (tester) async {
      final app = await App.open(tester);
      await app.press('Start');
      await app.pass(_second * 10);
      await app.press('Lap');
      await app.pass(_second * 5);
      await app.press('Pause');
      await app.press('Reset');
      expect(app.time, '00:00.00');
      expect(find.text('Lap 1'), findsNothing);

      await app.tap('Undo reset');
      expect(app.time, '00:15.00');
      expect(find.text('Lap 1'), findsOneWidget);
      expect(find.text('Undo reset'), findsNothing);
    });

    testWidgets('of a running stopwatch starts again from zero', (
      tester,
    ) async {
      final app = await App.open(tester);
      await app.press('Start');
      await app.pass(_second * 10);
      await app.press('Reset');
      expect(app.time, '00:00.00');
      await app.pass(_second * 4);
      expect(app.time, '00:04.00');

      // As if it had not happened.
      await app.tap('Undo reset');
      expect(app.time, '00:14.00');
      await app.pass(_second);
      expect(app.time, '00:15.00');
    });

    testWidgets('by two taps or with a pause can still be undone', (
      tester,
    ) async {
      final app = await App.open(tester);
      await app.press('Start');
      await app.pass(const Duration(hours: 1));
      await app.press('Lap');
      await app.press('Reset');
      await app.pass(const Duration(milliseconds: 200));
      await app.press('Reset');
      await app.pass(_second);
      await app.press('Pause');
      await app.tap('Undo reset');
      expect(app.time, '1:00:01.20');
      expect(find.text('Lap 1'), findsOneWidget);
    });

    testWidgets('of the next measurement brings back that one', (tester) async {
      final app = await App.open(tester);
      await app.press('Start');
      await app.pass(const Duration(hours: 1));
      await app.press('Reset');
      await app.pass(_second * 30);
      await app.press('Reset');
      await app.tap('Undo reset');
      expect(app.time, '00:30.00');
    });

    testWidgets('is final once something new is measured', (tester) async {
      final app = await App.open(tester);
      await app.press('Start');
      await app.pass(_second * 10);
      await app.press('Pause');
      await app.press('Reset');
      await app.press('Start');
      expect(find.text('Undo reset'), findsNothing);
    });
  });

  group('closed and opened again', () {
    testWidgets('goes on counting', (tester) async {
      final app = await App.open(tester);
      await app.press('Start');
      await app.pass(_second * 10);
      await app.press('Lap');
      await app.pass(_second * 5);

      await app.reopen(() => app.clock.pass(const Duration(hours: 2)));
      expect(app.time, '2:00:15.00');
      expect(app.laps.first, 'Lap 2');
      expect(find.byTooltip('Pause'), findsOneWidget);
      await app.pass(_second);
      expect(app.time, '2:00:16.00');
    });

    testWidgets('keeps a paused time', (tester) async {
      final app = await App.open(tester);
      await app.press('Start');
      await app.pass(_second * 10);
      await app.press('Pause');
      await app.reopen(() => app.clock.pass(const Duration(days: 3)));
      expect(app.time, '00:10.00');
      expect(find.byTooltip('Start'), findsOneWidget);
    });

    testWidgets('stays at zero after a reset', (tester) async {
      final app = await App.open(tester);
      await app.press('Start');
      await app.pass(_second * 10);
      await app.press('Pause');
      await app.press('Reset');
      await app.reopen(() {});
      expect(app.time, '00:00.00');
      expect(app.isEnabled('Reset'), isFalse);
    });
  });

  testWidgets('shows the right time at once when it comes back on screen', (
    tester,
  ) async {
    final app = await App.open(tester);
    await app.press('Start');
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
      ..handleAppLifecycleStateChanged(AppLifecycleState.paused);
    app.clock.pass(const Duration(minutes: 30));
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(app.time, '30:00.00');
  });
}
