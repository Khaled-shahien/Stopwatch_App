import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stopwatch_app/core/format_elapsed.dart';
import 'package:stopwatch_app/features/stopwatch/domain/session.dart';
import 'package:stopwatch_app/features/stopwatch/presentation/widgets/stopwatch_dial.dart';

/// The lap that is going on and the recorded ones, newest first.
class LapList extends StatefulWidget {
  const LapList({
    super.key,
    required this.session,
    required this.now,
    required this.onCopy,
  });

  final Session session;
  final ValueListenable<Duration> now;
  final VoidCallback onCopy;

  @override
  State<LapList> createState() => _LapListState();
}

class _LapListState extends State<LapList> {
  final _scroll = ScrollController();

  @override
  void didUpdateWidget(LapList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.session.laps.length <= oldWidget.session.laps.length) return;
    // Back to the top, where the new lap is seen and read out.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.jumpTo(0);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final count = session.laps.length;
    final extremes = session.extremes;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 24, right: 12),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text('Laps', style: theme.textTheme.titleMedium),
                ),
              ),
              IconButton(
                onPressed: widget.onCopy,
                tooltip: 'Copy laps',
                icon: const Icon(Icons.copy_rounded, size: 22),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            itemCount: count + 1,
            separatorBuilder: (_, _) =>
                Divider(height: 1, color: colors.outlineVariant),
            itemBuilder: (context, index) {
              if (index == 0) {
                return ValueListenableBuilder(
                  valueListenable: widget.now,
                  builder: (context, now, _) =>
                      _LapRow(number: count + 1, time: session.currentLap(now)),
                );
              }
              final lap = count - index;
              return _LapRow(
                number: lap + 1,
                time: session.lapTime(lap),
                total: session.laps[lap],
                mark: lap == extremes?.fastest
                    ? ('Fastest', colors.secondary)
                    : lap == extremes?.slowest
                    ? ('Slowest', colors.tertiary)
                    : null,
                isLatest: index == 1,
              );
            },
          ),
        ),
      ],
    );
  }
}

class _LapRow extends StatelessWidget {
  const _LapRow({
    required this.number,
    required this.time,
    this.total,
    this.mark,
    this.isLatest = false,
  });

  final int number;
  final Duration time;

  /// The time from the start, `null` for the lap that is going on.
  final Duration? total;

  /// The word and colour of a special lap.
  final (String, Color)? mark;

  /// Read out by a screen reader as soon as it is there.
  final bool isLatest;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final body = theme.textTheme.bodyLarge!;

    final name = Text.rich(
      TextSpan(
        text: 'Lap $number',
        children: [
          if (mark case (final word, final color))
            TextSpan(
              text: '  $word',
              style: theme.textTheme.labelLarge?.copyWith(color: color),
            ),
        ],
      ),
      style: body.copyWith(color: colors.onSurfaceVariant),
    );
    Widget digits(Duration value, Color color, {String? spoken}) => FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerEnd,
      child: Text(
        formatElapsed(value),
        semanticsLabel: spoken,
        style: body.merge(digitStyle).copyWith(color: color),
      ),
    );
    final lapTime = digits(time, mark?.$2 ?? colors.onSurface);
    final totalTime = total == null
        ? const SizedBox.shrink()
        : digits(
            total!,
            colors.onSurfaceVariant,
            spoken: 'total ${formatElapsed(total!)}',
          );

    return MergeSemantics(
      child: Semantics(
        liveRegion: isLatest,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          // Large text does not fit in one line.
          child: MediaQuery.textScalerOf(context).scale(16) > 22
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    name,
                    SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        spacing: 16,
                        children: [lapTime, totalTime],
                      ),
                    ),
                  ],
                )
              : Row(
                  children: [
                    Expanded(flex: 4, child: name),
                    Expanded(
                      flex: 3,
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: lapTime,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 3,
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: totalTime,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
