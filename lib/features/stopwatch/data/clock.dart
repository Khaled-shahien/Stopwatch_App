import 'uptime_other.dart' if (dart.library.io) 'uptime_native.dart' as native;

/// The two clocks of the phone.
class Clock {
  const Clock();

  /// The time since the phone was switched on. It never jumps and goes on
  /// while the phone sleeps, unlike the [Stopwatch] of Dart, but it begins
  /// again after a restart.
  Duration uptime() => native.uptime();

  /// A name that the system gives itself at every start, `null` where there is
  /// none. It tells a restart from a changed date.
  String? bootId() => native.bootId();

  /// The date and time. It survives a restart, but can be changed by hand.
  DateTime now() => DateTime.now();
}
