import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/enums.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utilities/strength.dart';
import '../../../core/utilities/units.dart';
import '../../../shared/labels.dart';
import '../../../shared/models/workout_detail.dart';
import '../../../shared/widgets/common.dart';
import '../../settings/application/settings_controller.dart';

/// Side-by-side comparison of two workouts (older on the left).
class CompareScreen extends ConsumerWidget {
  const CompareScreen({super.key, required this.leftId, required this.rightId});
  final int leftId;
  final int rightId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final unit = ref.watch(settingsProvider.select((s) => s.weightUnit));
    final left = ref.watch(workoutDetailProvider(leftId)).value;
    final right = ref.watch(workoutDetailProvider(rightId)).value;
    if (left == null || right == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
    }
    final ids = <int>[
      for (final e in right.exercises) e.exercise.id,
      for (final e in left.exercises)
        if (right.exerciseById(e.exercise.id) == null) e.exercise.id,
    ];

    Widget header(WorkoutDetail w) => Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(w.workout.name, style: theme.textTheme.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(fmtDate(context, w.date), style: theme.textTheme.bodySmall),
              Text('${displayVolume(w.volume, unit)} · ${formatDuration(w.duration)}',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            ],
          ),
        );

    Widget sets(WorkoutExerciseDetail? e) => Expanded(
          child: e == null || e.completedSets.isEmpty
              ? Text('—', style: theme.textTheme.bodyMedium)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final WorkoutSet s in e.completedSets)
                      Text('${displayWeight(s.weight, unit)} × ${s.reps}',
                          style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
                  ],
                ),
        );

    final volumeTrend = compareValues(right.volume, left.volume, tolerance: 0.5);
    return Scaffold(
      appBar: AppBar(title: Text(l.compare)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            child: Column(
              children: [
                Row(children: [header(left), const SizedBox(width: 12), header(right)]),
                const SizedBox(height: 10),
                Row(children: [
                  Text(l.volume, style: theme.textTheme.labelLarge),
                  const Spacer(),
                  TrendBadge(trend: volumeTrend),
                ]),
              ],
            ),
          ),
          const SizedBox(height: 12),
          for (final id in ids)
            Builder(builder: (context) {
              final a = left.exerciseById(id);
              final b = right.exerciseById(id);
              final name = (b ?? a)!.exercise.name;
              Trend? t;
              if (a != null && b != null && a.completedSets.isNotEmpty && b.completedSets.isNotEmpty) {
                t = compareExerciseToPrevious(
                    b, PreviousPerformance(workout: left.workout, detail: a));
              }
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Expanded(child: Text(name, style: theme.textTheme.titleSmall)),
                        if (t != null) TrendBadge(trend: t),
                      ]),
                      const SizedBox(height: 8),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [sets(a), const SizedBox(width: 12), sets(b)],
                      ),
                      if (a != null && b != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            '${l.recordE1rm}: ${_e1rm(a, unit)} → ${_e1rm(b, unit)}',
                            style: theme.textTheme.bodySmall?.copyWith(color: context.colors.muted),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  String _e1rm(WorkoutExerciseDetail e, WeightUnit unit) {
    final v = e.bestEstimatedOneRepMax;
    return v > 0 ? displayWeightWithUnit(v, unit) : '—';
  }
}
