import 'package:material_ui/material_ui.dart';
import 'package:stopwatch_app/core/constants.dart';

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
    final colors = Theme.of(context).colorScheme;
    final color = isRunning ? colors.error : colors.primary;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 28),
      child: Row(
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
      ),
    );
  }
}
