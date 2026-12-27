import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

import 'uptime_other.dart' as other;

/// `struct timespec` of the C library.
final class _TimeSpec extends Struct {
  @Long()
  external int seconds;

  @Long()
  external int nanoseconds;
}

typedef _ClockGetTime = Int32 Function(Int32 clock, Pointer<_TimeSpec> time);

/// The clock that also counts the time asleep. The numbers are part of the
/// interface of each system: `CLOCK_BOOTTIME`, and `CLOCK_MONOTONIC` of Apple.
final int? _clock = Platform.isAndroid || Platform.isLinux
    ? 7
    : Platform.isIOS || Platform.isMacOS
    ? 6
    : null;

final _clockGetTime = DynamicLibrary.process()
    .lookupFunction<_ClockGetTime, int Function(int, Pointer<_TimeSpec>)>(
      'clock_gettime',
      isLeaf: true,
    );

/// One place in memory that every reading uses again.
final _time = calloc<_TimeSpec>();

Duration uptime() {
  final clock = _clock;
  if (clock == null || _clockGetTime(clock, _time) != 0) return other.uptime();
  return Duration(
    seconds: _time.ref.seconds,
    microseconds: _time.ref.nanoseconds ~/ 1000,
  );
}

String? bootId() {
  if (!Platform.isAndroid && !Platform.isLinux) return null;
  try {
    return File('/proc/sys/kernel/random/boot_id').readAsStringSync().trim();
  } on FileSystemException {
    return null;
  }
}
