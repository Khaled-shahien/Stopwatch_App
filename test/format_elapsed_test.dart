import 'package:flutter_test/flutter_test.dart';
import 'package:stopwatch_app/core/format_elapsed.dart';

void main() {
  test('formats minutes, hours and hundredths', () {
    expect(formatElapsed(const Duration(milliseconds: 9)), '00:00.00');
    expect(formatElapsed(const Duration(milliseconds: 1239)), '00:01.23');
    expect(formatElapsed(const Duration(minutes: 59, seconds: 59)), '59:59.00');
    expect(formatElapsed(const Duration(hours: 1, seconds: 5)), '1:00:05.00');
  });
}
