import 'package:stopwatch_app/core/format_elapsed.dart';

/// One measurement: the time so far and its laps.
///
/// Every `now` is a reading of a clock that never jumps and does not stop
/// while the phone sleeps, see `Clock.uptime`.
class Session {
  const Session({
    this.before = Duration.zero,
    this.startedAt,
    this.laps = const [],
  });

  /// The time measured before the last pause.
  final Duration before;

  /// When it was started last, `null` while it is paused.
  final Duration? startedAt;

  /// The elapsed time at each lap, oldest first.
  final List<Duration> laps;

  bool get isRunning => startedAt != null;

  bool get isEmpty => !isRunning && before == Duration.zero;

  /// Never less than before the last start, whatever the clock says.
  Duration elapsed(Duration now) => switch (startedAt) {
    final started? when now > started => before + (now - started),
    _ => before,
  };

  Session start(Duration now) =>
      isRunning ? this : Session(before: before, startedAt: now, laps: laps);

  Session pause(Duration now) => Session(before: elapsed(now), laps: laps);

  Session lap(Duration now) => Session(
    before: before,
    startedAt: startedAt,
    laps: [...laps, elapsed(now)],
  );

  /// Back to zero. A running stopwatch keeps running.
  Session reset(Duration now) => Session(startedAt: isRunning ? now : null);

  /// How long the lap at [index] took by itself.
  Duration lapTime(int index) =>
      laps[index] - (index == 0 ? Duration.zero : laps[index - 1]);

  /// The time since the last lap.
  Duration currentLap(Duration now) =>
      elapsed(now) - (laps.isEmpty ? Duration.zero : laps.last);

  /// The index of the fastest and of the slowest lap, `null` until two laps
  /// differ. The first one counts when several are equal.
  ({int fastest, int slowest})? get extremes {
    if (laps.isEmpty) return null;
    var fastest = 0;
    var slowest = 0;
    for (var i = 1; i < laps.length; i++) {
      if (lapTime(i) < lapTime(fastest)) fastest = i;
      if (lapTime(i) > lapTime(slowest)) slowest = i;
    }
    return fastest == slowest ? null : (fastest: fastest, slowest: slowest);
  }

  /// All laps as text, to paste into a message or a sheet.
  String describeLaps() => [
    for (final (index, total) in laps.indexed)
      'Lap ${index + 1}: ${formatElapsed(lapTime(index))} '
          '(total ${formatElapsed(total)})',
  ].join('\n');
}
