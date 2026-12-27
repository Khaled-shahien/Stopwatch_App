import 'package:material_ui/material_ui.dart';
import 'package:stopwatch_app/core/format_elapsed.dart';

/// Digits that keep their place while they change.
const digitStyle = TextStyle(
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
    final colors = Theme.of(context).colorScheme;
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
                CircularProgressIndicator(
                  value: 1,
                  strokeWidth: 15,
                  color: colors.outlineVariant,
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
                          style: digitStyle.copyWith(
                            fontSize: 60,
                            fontWeight: FontWeight.bold,
                            color: colors.onSurface,
                          ),
                        ),
                        Text(
                          formatHundredths(elapsed),
                          style: digitStyle.copyWith(
                            fontSize: 30,
                            color: colors.onSurfaceVariant,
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
