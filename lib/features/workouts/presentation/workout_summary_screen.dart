import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/enums.dart';
import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utilities/units.dart';
import '../../../shared/labels.dart';
import '../../../shared/models/workout_detail.dart';
import '../../../shared/widgets/common.dart';
import '../../personal_records/domain/record_calculator.dart';
import '../../settings/application/settings_controller.dart';

/// Shown after finishing a workout: totals, comparison and new records.
class WorkoutSummaryScreen extends ConsumerWidget {
  const WorkoutSummaryScreen({super.key, required this.workoutId, required this.newRecords});
  final int workoutId;
  final List<RecordEvent> newRecords;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final unit = ref.watch(settingsProvider.select((s) => s.weightUnit));
    final async = ref.watch(workoutDetailProvider(workoutId));
    final history = ref.watch(completedWorkoutsProvider).value ?? const <WorkoutDetail>[];
    final streak = ref.watch(streakProvider);

    return Scaffold(
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(onPressed: () => Navigator.pop(context), child: Text(l.done)),
        ),
      ),
      body: AsyncView(
        value: async,
        data: (w) {
          if (w == null) return const SizedBox();
          final names = {for (final e in w.exercises) e.exercise.id: e.exercise.name};
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 56, 16, 24),
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.6, end: 1),
                duration: const Duration(milliseconds: 600),
                curve: Curves.elasticOut,
                builder: (_, v, child) => Transform.scale(scale: v, child: child),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: theme.colorScheme.primary.withValues(alpha: 0.15),
                    ),
                    child: Icon(Icons.emoji_events, size: 56, color: theme.colorScheme.primary),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(l.workoutComplete,
                  textAlign: TextAlign.center, style: theme.textTheme.headlineMedium),
              const SizedBox(height: 4),
              Text(w.workout.name,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              if (streak != null && streak.current > 0) ...[
                const SizedBox(height: 10),
                Center(
                  child: Pill(l.streakValue(streak.current),
                      icon: Icons.local_fire_department, color: context.colors.gold),
                ),
              ],
              const SizedBox(height: 24),
              StatGrid(children: [
                StatTile(
                    icon: Icons.timer_outlined, label: l.duration, value: formatDuration(w.duration)),
                StatTile(
                    icon: Icons.scale_outlined,
                    label: l.volume,
                    value: displayVolume(w.volume, unit),
                    accent: theme.colorScheme.secondary),
                StatTile(
                    icon: Icons.check_circle_outline,
                    label: l.sets,
                    value: '${w.completedSetCount}',
                    accent: context.colors.success),
                StatTile(
                    icon: Icons.repeat,
                    label: l.reps,
                    value: '${w.totalReps}',
                    accent: context.colors.info),
              ]),
              if (newRecords.isNotEmpty) ...[
                SectionHeader(l.newPersonalRecords),
                for (final r in newRecords)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: AppCard(
                      borderColor: context.colors.gold.withValues(alpha: 0.5),
                      child: Row(children: [
                        Icon(Icons.military_tech, color: context.colors.gold),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(names[r.exerciseId] ?? '',
                                  style: theme.textTheme.titleSmall),
                              Text(recordTypeLabel(l, r.type),
                                  style: theme.textTheme.bodySmall
                                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                            ],
                          ),
                        ),
                        Text(_recordValue(r.type, r.value, unit),
                            style: theme.textTheme.titleMedium?.copyWith(color: context.colors.gold)),
                      ]),
                    ),
                  ),
              ],
              SectionHeader(l.exercises),
              for (final e in w.exercises)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: AppCard(
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(e.exercise.name, style: theme.textTheme.titleSmall),
                              Text(
                                e.entry.skipped
                                    ? l.skipped
                                    : e.completedSets
                                        .map((s) => '${displayWeight(s.weight, unit)}×${s.reps}')
                                        .join('  '),
                                style: theme.textTheme.bodySmall
                                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                        if (compareExerciseToPrevious(
                                e,
                                findPreviousPerformance(history, e.exercise.id,
                                    before: w.date, excludeWorkoutId: w.id)) case final t?)
                          TrendBadge(trend: t),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

String _recordValue(RecordType type, double value, WeightUnit unit) => switch (type) {
      RecordType.maxReps => formatNumber(value, decimals: 0),
      RecordType.bestSetVolume => displayVolume(value, unit),
      _ => displayWeightWithUnit(value, unit),
    };

String recordValueText(RecordType type, double value, WeightUnit unit) =>
    _recordValue(type, value, unit);
