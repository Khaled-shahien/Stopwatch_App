/// `mm:ss`, or `h:mm:ss` from one hour on.
String formatMinutesSeconds(Duration elapsed) {
  String two(int value) => value.toString().padLeft(2, '0');
  final minutes = two(elapsed.inMinutes % 60);
  final seconds = two(elapsed.inSeconds % 60);
  return elapsed.inHours > 0
      ? '${elapsed.inHours}:$minutes:$seconds'
      : '$minutes:$seconds';
}

/// The hundredths of a second, always two digits.
String formatHundredths(Duration elapsed) =>
    (elapsed.inMilliseconds % 1000 ~/ 10).toString().padLeft(2, '0');

/// `mm:ss.hh`, used for laps.
String formatElapsed(Duration elapsed) =>
    '${formatMinutesSeconds(elapsed)}.${formatHundredths(elapsed)}';
