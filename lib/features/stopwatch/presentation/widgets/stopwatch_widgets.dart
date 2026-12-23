import 'package:material_ui/material_ui.dart';
import 'package:stopwatch_app/core/constants.dart';
import 'package:stopwatch_app/core/format_elapsed.dart';

const _digits = TextStyle(
  fontFamily: 'monospace',
  fontFeatures: [FontFeature.tabularFigures()],
);

/// The ring with the elapsed time; one turn is one minute.
class StopwatchDial extends StatelessWidget {
  const StopwatchDial({
    super.key,
    required this.elapsed,
    required this.isRunning,
  });

  final Duration elapsed;
  final bool isRunning;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      // Read on demand; announcing every change would never stop.
      label: isRunning ? 'Running' : 'Elapsed time',
      value: formatElapsed(elapsed),
      child: ExcludeSemantics(
        // Scales down with the space that is left, e.g. in landscape.
        child: FittedBox(
          child: SizedBox.square(
            dimension: 300,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const CircularProgressIndicator(
                  value: 1,
                  strokeWidth: 15,
                  color: Color(0x1A808080),
                ),
                CircularProgressIndicator(
                  value: elapsed.inMilliseconds % 60000 / 60000,
                  strokeWidth: 15,
                  strokeCap: StrokeCap.round,
                ),
                Padding(
                  padding: const EdgeInsets.all(36),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          formatMinutesSeconds(elapsed),
                          style: _digits.copyWith(
                            fontSize: 60,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          formatHundredths(elapsed),
                          style: _digits.copyWith(
                            fontSize: 30,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Reset, start/pause and lap.
class StopwatchControls extends StatelessWidget {
  const StopwatchControls({
    super.key,
    required this.isRunning,
    required this.onToggle,
    required this.onReset,
    required this.onLap,
  });

  final bool isRunning;
  final VoidCallback onToggle;

  /// `null` while there is nothing to reset.
  final VoidCallback? onReset;

  /// `null` while the stopwatch is not running.
  final VoidCallback? onLap;

  @override
  Widget build(BuildContext context) {
    final color = isRunning ? AppColors.error : AppColors.primary;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        IconButton.filledTonal(
          onPressed: onReset,
          tooltip: 'Reset',
          iconSize: 28,
          padding: const EdgeInsets.all(14),
          icon: const Icon(Icons.refresh_rounded),
        ),
        AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : AppConstants.animationDuration,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.4),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          child: IconButton.filled(
            onPressed: onToggle,
            tooltip: isRunning ? 'Pause' : 'Start',
            iconSize: 40,
            padding: const EdgeInsets.all(20),
            style: IconButton.styleFrom(backgroundColor: color),
            icon: Icon(
              isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
            ),
          ),
        ),
        IconButton.filledTonal(
          onPressed: onLap,
          tooltip: 'Lap',
          iconSize: 28,
          padding: const EdgeInsets.all(14),
          icon: const Icon(Icons.flag_outlined),
        ),
      ],
    );
  }
}

/// The recorded laps, newest first.
class LapList extends StatelessWidget {
  const LapList({super.key, required this.laps});

  /// The elapsed time at each lap, oldest first.
  final List<Duration> laps;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      itemCount: laps.length,
      itemBuilder: (context, index) {
        final lap = laps.length - 1 - index;
        final start = lap == 0 ? Duration.zero : laps[lap - 1];
        return MergeSemantics(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            // Wraps instead of overflowing with large text.
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 24,
              children: [
                Text(
                  'Lap ${lap + 1}',
                  style: const TextStyle(color: AppColors.textMuted),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '+${formatElapsed(laps[lap] - start)}',
                    style: _digits.copyWith(color: AppColors.secondary),
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    formatElapsed(laps[lap]),
                    style: _digits.copyWith(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
