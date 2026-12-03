import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stopwatch_app/main.dart';

void main() {
  testWidgets('Stopwatch app starts correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const StopwatchApp());

    expect(find.byType(Scaffold), findsOneWidget);
    expect(find.text('STOPWATCH'), findsOneWidget);
  });
}
