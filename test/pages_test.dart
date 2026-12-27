import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/open_stopwatch.dart';

void main() {
  final pages = <String, Future<void> Function(App app)>{
    'ready': (app) async {
      expect(find.byTooltip('Start').hitTestable(), findsOneWidget);
    },
    'running for long, with laps': (app) async {
      await app.press('Start');
      for (final seconds in [70, 64, 81]) {
        await app.pass(Duration(seconds: seconds));
        await app.press('Lap');
      }
      await app.pass(const Duration(hours: 12, minutes: 34, seconds: 56));
      expect(find.text('Lap 4').hitTestable(), findsOneWidget);
      expect(find.byTooltip('Copy laps').hitTestable(), findsOneWidget);
      expect(find.byTooltip('Pause').hitTestable(), findsOneWidget);
    },
    'after a reset': (app) async {
      await app.press('Start');
      await app.pass(const Duration(seconds: 70));
      await app.press('Pause');
      await app.press('Reset');
      expect(find.text('Undo reset').hitTestable(), findsOneWidget);
    },
  };

  for (final MapEntry(key: name, value: go) in pages.entries) {
    for (final (size, scale, brightness) in const [
      (Size(390, 844), 1.0, Brightness.light),
      (Size(390, 844), 1.0, Brightness.dark),
      (Size(320, 568), 2.0, Brightness.light),
      (Size(740, 360), 1.3, Brightness.dark),
      (Size(568, 320), 2.0, Brightness.light),
      (Size(360, 340), 1.0, Brightness.dark),
      (Size(1024, 768), 1.0, Brightness.light),
    ]) {
      testWidgets('$name at $size, text × $scale, ${brightness.name}', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        final app = await App.open(
          tester,
          size: size,
          textScale: scale,
          brightness: brightness,
        );
        await go(app);
        if (name.contains('laps') && size == const Size(320, 568)) {
          // As large as asked for, not shrunk to fit.
          final lap = find.text('01:21.00');
          expect(tester.getRect(lap).size, tester.getSize(lap));
        }

        expect(tester.takeException(), isNull);
        for (final lap in ['01:21.00', '01:04.00']) {
          final time = find.text(lap);
          if (!tester.any(time)) continue;
          final row = find.ancestor(
            of: time,
            matching: find.byType(MergeSemantics),
          );
          final total = find.descendant(of: row, matching: find.byType(Text));
          // Next to each other with a gap, or on two lines.
          final gap = EdgeInsets.symmetric(horizontal: 8, vertical: -1);
          expect(
            gap
                .inflateRect(tester.getRect(time))
                .overlaps(tester.getRect(total.last)),
            isFalse,
          );
        }
        expect(
          Theme.of(tester.element(find.byType(Scaffold))).brightness,
          brightness,
        );
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      });
    }
  }
}
