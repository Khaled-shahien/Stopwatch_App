import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stopwatch_app/features/stopwatch/data/clock.dart';
import 'package:stopwatch_app/features/stopwatch/data/session_store.dart';
import 'package:stopwatch_app/features/stopwatch/domain/session.dart';

import 'helpers/open_stopwatch.dart';

const _minute = Duration(minutes: 1);

void main() {
  late FakeClock clock;
  late SessionStore store;
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    clock = FakeClock();
    store = SessionStore(clock: clock);
  });

  Future<Duration> elapsed() async =>
      (await store.load()).elapsed(clock.uptime());

  Future<void> start() => store.save(const Session().start(clock.uptime()));

  test('begins at zero', () async {
    expect((await store.load()).isEmpty, isTrue);
  });

  test('keeps the time and the laps', () async {
    var session = const Session().start(clock.uptime());
    clock.pass(_minute);
    session = session.lap(clock.uptime());
    clock.pass(const Duration(microseconds: 1234567));
    await store.save(session);
    clock.pass(_minute);

    final loaded = await store.load();
    expect(loaded.isRunning, isTrue);
    expect(loaded.laps, [_minute]);
    expect(
      await elapsed(),
      _minute * 2 + const Duration(microseconds: 1234567),
    );
  });

  test('a small correction of the date and time changes nothing', () async {
    await start();
    clock.pass(_minute);
    clock.time = clock.time.add(const Duration(seconds: 3));
    expect(await elapsed(), _minute);
  });

  test('nor does a date that was set back', () async {
    await start();
    clock.pass(_minute * 120);
    clock.time = clock.time.subtract(_minute * 110);
    expect(await elapsed(), _minute * 120);
    clock.time = clock.time.subtract(const Duration(days: 1));
    expect(await elapsed(), _minute * 120);
  });

  test('nor a date that was set forward, where a restart is known', () async {
    clock.boot = 'first';
    await start();
    clock.pass(_minute);
    clock.time = clock.time.add(const Duration(days: 1));
    expect(await elapsed(), _minute);
  });

  for (final boot in [null, 'first']) {
    group(boot == null ? 'without a boot id' : 'with a boot id', () {
      setUp(() => clock.boot = boot);

      test('goes on over a restart of the phone', () async {
        await start();
        clock
          ..pass(_minute * 3)
          ..restart(_minute);
        expect(await elapsed(), _minute * 4);
      });

      test('also when the phone is on for longer than before', () async {
        clock.sinceStart = _minute;
        await start();
        clock
          ..pass(_minute * 9)
          ..restart(_minute)
          ..pass(_minute * 5);
        expect(await elapsed(), _minute * 15);
      });

      test('never counts backwards', () async {
        for (final setBack in [_minute * 60, _minute * 600]) {
          clock.pass(_minute * 300);
          await start();
          clock.restart(-setBack);
          expect(await elapsed(), Duration.zero);
        }
      });
    });
  }

  test('a clock that runs backwards takes nothing away', () {
    final session = const Session(before: _minute).start(_minute * 5);
    expect(session.elapsed(_minute * 2), _minute);
  });

  test('what cannot be read is a new stopwatch', () async {
    for (final value in ['', '{', '[]', '{"elapsed": "1"}', '{"elapsed": 5}']) {
      SharedPreferences.setMockInitialValues({'session': value});
      expect((await store.load()).isEmpty, isTrue, reason: value);
    }
  });

  test('the clock of this computer runs', () async {
    const clock = Clock();
    final before = clock.uptime();
    final watch = Stopwatch()..start();
    await Future<void>.delayed(const Duration(milliseconds: 60));
    final passed = clock.uptime() - before;
    expect(before, greaterThan(Duration.zero));
    expect(
      (passed - watch.elapsed).abs(),
      lessThan(const Duration(milliseconds: 20)),
    );
  });

  test('the clock is the one that also counts the time asleep', () {
    // The first number is the time since the start, sleep included.
    final uptime = File('/proc/uptime').readAsStringSync().split(' ').first;
    expect(
      const Clock().uptime().inMilliseconds / 1000,
      closeTo(double.parse(uptime), 1),
    );
    expect(const Clock().bootId(), hasLength(36));
  }, testOn: 'linux');
}
