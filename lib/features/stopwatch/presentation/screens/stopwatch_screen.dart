import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stopwatch_app/core/constants.dart';
import 'package:stopwatch_app/features/stopwatch/data/session_store.dart';
import 'package:stopwatch_app/features/stopwatch/domain/session.dart';
import 'package:stopwatch_app/features/stopwatch/presentation/widgets/lap_list.dart';
import 'package:stopwatch_app/features/stopwatch/presentation/widgets/stopwatch_controls.dart';
import 'package:stopwatch_app/features/stopwatch/presentation/widgets/stopwatch_dial.dart';

class StopwatchScreen extends StatefulWidget {
  const StopwatchScreen({
    super.key,
    required this.store,
    required this.session,
  });

  final SessionStore store;
  final Session session;

  @override
  State<StopwatchScreen> createState() => _StopwatchScreenState();
}

class _StopwatchScreenState extends State<StopwatchScreen>
    with SingleTickerProviderStateMixin {
  late Session _session = widget.session;

  /// What the last reset cleared, until something new is measured.
  Session? _beforeReset;

  /// Two resets within this time are one: a finger that tapped twice.
  static const _doubleTap = Duration(seconds: 2);

  /// The time of the current frame. Only what shows it is built again.
  late final _now = ValueNotifier(_readClock());

  /// Runs with the stopwatch, and rests while the app is not on screen.
  late final Ticker _ticker = createTicker((_) => _now.value = _readClock());

  @override
  void initState() {
    super.initState();
    _tick();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _now.dispose();
    super.dispose();
  }

  Duration _readClock() => widget.store.clock.uptime();

  void _tick() {
    if (_session.isRunning == _ticker.isActive) return;
    _session.isRunning ? unawaited(_ticker.start()) : _ticker.stop();
  }

  void _change(Session Function(Duration now) next, {Session? beforeReset}) {
    setState(() {
      _session = next(_readClock());
      _beforeReset = beforeReset;
    });
    _tick();
    unawaited(_save());
  }

  Future<void> _save() async {
    try {
      await widget.store.save(_session);
    } on Object catch (error, stack) {
      // The stopwatch itself is right; only closing the app would lose it.
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack),
      );
    }
  }

  void _toggle() {
    unawaited(HapticFeedback.lightImpact());
    if (_session.isRunning) {
      _change(_session.pause, beforeReset: _beforeReset);
    } else {
      _change(_session.start);
    }
  }

  void _lap() {
    unawaited(HapticFeedback.selectionClick());
    _change(_session.lap);
  }

  void _reset() {
    unawaited(HapticFeedback.lightImpact());
    final isSecondTap = _session.elapsed(_readClock()) < _doubleTap;
    _change(
      _session.reset,
      beforeReset: isSecondTap ? _beforeReset ?? _session : _session,
    );
  }

  void _undoReset() {
    final before = _beforeReset!;
    _change((_) => before);
  }

  /// Below this height the controls go next to the dial.
  static const double _lowHeight = 480;

  Future<void> _copyLaps() async {
    final messenger = ScaffoldMessenger.of(context);
    final isLow = MediaQuery.sizeOf(context).height < _lowHeight;
    await Clipboard.setData(ClipboardData(text: _session.describeLaps()));
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: const Text('Laps copied'),
          behavior: SnackBarBehavior.floating,
          // Above the controls, which stay in reach.
          margin: EdgeInsets.fromLTRB(16, 0, 16, isLow ? 16 : 144),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final dial = Padding(
      padding: const EdgeInsets.all(16),
      child: ValueListenableBuilder(
        valueListenable: _now,
        builder: (context, now, _) => StopwatchDial(
          elapsed: _session.elapsed(now),
          isRunning: _session.isRunning,
        ),
      ),
    );
    final controls = StopwatchControls(
      isRunning: _session.isRunning,
      onToggle: _toggle,
      onReset: _session.isEmpty ? null : _reset,
      onLap: _session.isRunning ? _lap : null,
    );
    final laps = LapList(session: _session, now: _now, onCopy: _copyLaps);
    // Keeps its place, so that nothing moves when the button comes and goes.
    final undo = SizedBox(
      height: 56,
      child: _beforeReset == null
          ? null
          : Center(
              child: TextButton.icon(
                onPressed: _undoReset,
                icon: const Icon(Icons.undo_rounded),
                label: const Text('Undo reset'),
              ),
            ),
    );
    final hasLaps = _session.laps.isNotEmpty;

    return AnnotatedRegion(
      value: theme.brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              // A phone on its side: dial and controls next to each other.
              if (constraints.maxHeight < _lowHeight &&
                  constraints.maxWidth > constraints.maxHeight) {
                return Row(
                  children: [
                    Expanded(child: Center(child: dial)),
                    SizedBox(
                      // The three buttons need their room in split screen too.
                      width: math.max(224, constraints.maxWidth / 2),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          controls,
                          if (hasLaps) Expanded(child: laps) else undo,
                        ],
                      ),
                    ),
                  ],
                );
              }
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppConstants.maxWidth,
                  ),
                  child: Column(
                    children: [
                      // On a small phone the laps need the room more.
                      if (constraints.maxHeight >= 640)
                        Padding(
                          padding: const EdgeInsets.only(top: 24, bottom: 8),
                          child: Semantics(
                            header: true,
                            child: Text(
                              'STOPWATCH',
                              style: theme.textTheme.titleLarge?.copyWith(
                                letterSpacing: 4,
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      Expanded(flex: 3, child: Center(child: dial)),
                      if (hasLaps) Expanded(flex: 3, child: laps) else undo,
                      controls,
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
