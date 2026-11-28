import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utilities/units.dart';
import '../../../shared/labels.dart';
import '../application/rest_timer_controller.dart';

const timerPresets = [60, 90, 120, 180];

/// Rebuilds its child several times a second while the timer runs.
class _Ticker extends StatefulWidget {
  const _Ticker({required this.active, required this.builder});
  final bool active;
  final WidgetBuilder builder;

  @override
  State<_Ticker> createState() => _TickerState();
}

class _TickerState extends State<_Ticker> {
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(covariant _Ticker oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    if (widget.active && _t == null) {
      _t = Timer.periodic(const Duration(milliseconds: 250), (_) => setState(() {}));
    } else if (!widget.active) {
      _t?.cancel();
      _t = null;
    }
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context);
}

/// Compact bar shown at the bottom of the workout screen.
class RestTimerBar extends ConsumerWidget {
  const RestTimerBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(restTimerProvider);
    final ctrl = ref.read(restTimerProvider.notifier);
    final l = context.l10n;
    final theme = Theme.of(context);
    final colors = context.colors;
    final visible = state.isActive || state.isFinished;

    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      child: !visible
          ? const SizedBox(width: double.infinity)
          : _Ticker(
              active: state.isRunning,
              builder: (context) {
                final finished = state.isFinished;
                final accent = finished ? colors.gold : theme.colorScheme.primary;
                return Material(
                  color: theme.colorScheme.surfaceContainerHigh,
                  child: SafeArea(
                    top: false,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        LinearProgressIndicator(
                          value: finished ? 1 : state.progress().clamp(0, 1),
                          minHeight: 3,
                          color: accent,
                          backgroundColor: Colors.transparent,
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
                          child: Row(
                            children: [
                              Icon(finished ? Icons.notifications_active : Icons.hourglass_bottom,
                                  color: accent),
                              const SizedBox(width: 10),
                              Expanded(
                                child: InkWell(
                                  onTap: () => showRestTimerSheet(context),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(finished ? l.restOver : l.rest,
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                                      Text(
                                        finished ? l.timeToLift : formatClock(state.remaining()),
                                        style: theme.textTheme.titleLarge?.copyWith(
                                            fontWeight: FontWeight.w800,
                                            fontFeatures: const [FontFeature.tabularFigures()]),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              if (!finished) ...[
                                TextButton(onPressed: () => ctrl.adjust(-15), child: const Text('-15')),
                                TextButton(onPressed: () => ctrl.adjust(15), child: const Text('+15')),
                                IconButton(
                                  icon: Icon(state.isPaused ? Icons.play_arrow : Icons.pause),
                                  onPressed: state.isPaused ? ctrl.resume : ctrl.pause,
                                ),
                              ],
                              IconButton(
                                tooltip: finished ? l.dismiss : l.skip,
                                icon: Icon(finished ? Icons.close : Icons.skip_next),
                                onPressed: finished ? ctrl.dismissFinished : ctrl.reset,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

Future<void> showRestTimerSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => const SafeArea(child: Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: RestTimerPanel(),
    )),
  );
}

/// Full timer with ring, presets and controls. Used in the sheet and the
/// standalone timer screen.
class RestTimerPanel extends ConsumerWidget {
  const RestTimerPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(restTimerProvider);
    final ctrl = ref.read(restTimerProvider.notifier);
    final l = context.l10n;
    final theme = Theme.of(context);
    return _Ticker(
      active: state.isRunning,
      builder: (context) {
        final remaining = state.remaining();
        final progress = state.isActive ? state.progress().clamp(0.0, 1.0) : 0.0;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.restTimer, style: theme.textTheme.titleLarge),
            const SizedBox(height: 20),
            SizedBox(
              width: 220,
              height: 220,
              child: CustomPaint(
                painter: _RingPainter(
                  progress: progress,
                  color: state.isFinished ? context.colors.gold : theme.colorScheme.primary,
                  track: theme.colorScheme.surfaceContainerHighest,
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        state.isFinished ? l.restOver : formatClock(remaining),
                        style: theme.textTheme.displaySmall?.copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()]),
                      ),
                      if (!state.isFinished)
                        Text(l.ofDuration(formatClock(Duration(seconds: state.totalSeconds))),
                            style: theme.textTheme.bodySmall
                                ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 8,
              children: [
                for (final p in timerPresets)
                  ChoiceChip(
                    label: Text(formatClock(Duration(seconds: p))),
                    selected: state.totalSeconds == p,
                    onSelected: (_) => ctrl.setDuration(p),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton.outlined(
                    tooltip: '-15s',
                    onPressed: () => ctrl.adjust(-15),
                    icon: const Icon(Icons.remove)),
                const SizedBox(width: 12),
                FilledButton.icon(
                  style: FilledButton.styleFrom(minimumSize: const Size(150, 56)),
                  onPressed: state.isRunning
                      ? ctrl.pause
                      : state.isPaused
                          ? ctrl.resume
                          : () => ctrl.start(),
                  icon: Icon(state.isRunning ? Icons.pause : Icons.play_arrow),
                  label: Text(state.isRunning
                      ? l.pause
                      : state.isPaused
                          ? l.resume
                          : l.start),
                ),
                const SizedBox(width: 12),
                IconButton.outlined(
                    tooltip: '+15s',
                    onPressed: () => ctrl.adjust(15),
                    icon: const Icon(Icons.add)),
              ],
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: ctrl.reset,
              icon: const Icon(Icons.restart_alt),
              label: Text(l.reset),
            ),
          ],
        );
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.progress, required this.color, required this.track});
  final double progress;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = math.min(size.width, size.height) / 2 - 8;
    final base = Paint()
      ..color = track
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12;
    canvas.drawCircle(center, radius, base);
    final arc = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 12;
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), -math.pi / 2,
        2 * math.pi * (1 - progress), false, arc);
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.progress != progress || old.color != color || old.track != track;
}

class RestTimerScreen extends StatelessWidget {
  const RestTimerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: const Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: RestTimerPanel(),
        ),
      ),
    );
  }
}
