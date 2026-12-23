import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stopwatch_app/core/constants.dart';
import 'package:stopwatch_app/features/stopwatch/presentation/widgets/stopwatch_widgets.dart';

class StopwatchScreen extends StatefulWidget {
  const StopwatchScreen({super.key, this.stopwatch});

  final Stopwatch? stopwatch;

  @override
  State<StopwatchScreen> createState() => _StopwatchScreenState();
}

class _StopwatchScreenState extends State<StopwatchScreen> {
  late final Stopwatch _stopwatch = widget.stopwatch ?? Stopwatch();
  final List<Duration> _laps = [];

  /// Redraws the time; exists only while the stopwatch runs.
  Timer? _refresh;

  @override
  void dispose() {
    _refresh?.cancel();
    _stopwatch.stop();
    super.dispose();
  }

  void _toggle() {
    unawaited(HapticFeedback.lightImpact());
    setState(() {
      if (_stopwatch.isRunning) {
        _stopwatch.stop();
        _refresh?.cancel();
        _refresh = null;
      } else {
        _stopwatch.start();
        _refresh = Timer.periodic(
          AppConstants.refreshInterval,
          (_) => setState(() {}),
        );
      }
    });
  }

  void _reset() {
    unawaited(HapticFeedback.lightImpact());
    setState(() {
      _stopwatch.reset();
      _laps.clear();
    });
  }

  void _lap() {
    unawaited(HapticFeedback.selectionClick());
    setState(() => _laps.add(_stopwatch.elapsed));
  }

  @override
  Widget build(BuildContext context) {
    final isRunning = _stopwatch.isRunning;
    final elapsed = _stopwatch.elapsed;

    final dial = Padding(
      padding: const EdgeInsets.all(16),
      child: StopwatchDial(elapsed: elapsed, isRunning: isRunning),
    );
    final controls = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 28),
      child: StopwatchControls(
        isRunning: isRunning,
        onToggle: _toggle,
        onReset: isRunning || elapsed > Duration.zero ? _reset : null,
        onLap: isRunning ? _lap : null,
      ),
    );

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            // A phone on its side: dial and controls next to each other.
            if (constraints.maxHeight < 480 &&
                constraints.maxWidth > constraints.maxHeight) {
              return Row(
                children: [
                  Expanded(child: Center(child: dial)),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        controls,
                        if (_laps.isNotEmpty)
                          Expanded(child: LapList(laps: _laps)),
                      ],
                    ),
                  ),
                ],
              );
            }
            return Column(
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 24, bottom: 8),
                  child: Text(
                    'STOPWATCH',
                    style: TextStyle(
                      letterSpacing: 4,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
                Expanded(flex: 3, child: Center(child: dial)),
                if (_laps.isNotEmpty)
                  Expanded(flex: 2, child: LapList(laps: _laps)),
                controls,
              ],
            );
          },
        ),
      ),
    );
  }
}
