import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:stopwatch_app/features/stopwatch/data/clock.dart';
import 'package:stopwatch_app/features/stopwatch/domain/session.dart';

/// Keeps the measurement on the device, so that it goes on after the app was
/// closed.
class SessionStore {
  const SessionStore({this.clock = const Clock()});

  final Clock clock;

  static const _key = 'session';

  /// A phone needs longer than this to start. When the date and time went on by
  /// so much more than the other clock, it was restarted in the meantime.
  static const _shortestRestart = Duration(seconds: 30);

  Future<void> save(Session session) async {
    final uptime = clock.uptime();
    final json = jsonEncode({
      'elapsed': session.elapsed(uptime).inMicroseconds,
      'laps': [for (final lap in session.laps) lap.inMicroseconds],
      if (session.isRunning)
        'savedAt': {
          'uptime': uptime.inMicroseconds,
          'time': clock.now().microsecondsSinceEpoch,
          'boot': ?clock.bootId(),
        },
    });
    final preferences = await SharedPreferences.getInstance();
    if (!await preferences.setString(_key, json)) {
      throw StateError('The stopwatch could not be saved');
    }
  }

  /// The last measurement, or a new one when there is none that can be read.
  Future<Session> load() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final json = preferences.getString(_key);
      return json == null ? const Session() : _read(json);
    } on Object {
      return const Session();
    }
  }

  Session _read(String json) {
    final data = jsonDecode(json) as Map<String, dynamic>;
    final elapsed = Duration(microseconds: data['elapsed'] as int);
    final laps = [
      for (final lap in data['laps'] as List)
        Duration(microseconds: lap as int),
    ];
    final savedAt = data['savedAt'] as Map<String, dynamic>?;
    if (savedAt == null) return Session(before: elapsed, laps: laps);

    final uptime = clock.uptime();
    return Session(
      before: elapsed + _since(savedAt, uptime),
      startedAt: uptime,
      laps: laps,
    );
  }

  Duration _since(Map<String, dynamic> savedAt, Duration uptime) {
    final byUptime = uptime - Duration(microseconds: savedAt['uptime'] as int);
    final byTime = clock.now().difference(
      DateTime.fromMicrosecondsSinceEpoch(savedAt['time'] as int),
    );
    final wasRestarted = switch ((savedAt['boot'], clock.bootId())) {
      (final String before, final String now) => before != now,
      _ => byUptime.isNegative || byTime - byUptime > _shortestRestart,
    };
    if (!wasRestarted) return byUptime;
    return byTime.isNegative ? Duration.zero : byTime;
  }
}
