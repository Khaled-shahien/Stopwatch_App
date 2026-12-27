import 'uptime_other.dart' if (dart.library.ffi) 'uptime_native.dart' as native;

/// The two clocks of the phone.
class Clock {
  const Clock();

  /// The time since the phone was switched on. It never jumps and goes on
  /// while the phone sleeps, unlike the [Stopwatch] of Dart, but it begins
  /// again after a restart.
  Duration uptime() => native.uptime();

  /// The date and time. It survives a restart, but can be changed by hand.
  DateTime now() => DateTime.now();
}
