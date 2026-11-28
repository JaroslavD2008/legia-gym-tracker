import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/enums.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utilities/strength.dart';
import '../../../core/utilities/units.dart';
import '../../../shared/labels.dart';
import '../../../shared/widgets/charts.dart';
import '../../../shared/widgets/common.dart';
import '../../exercises/presentation/exercise_edit_screen.dart';
import '../../history/presentation/workout_detail_screen.dart';
import '../../personal_records/presentation/goal_edit_sheet.dart';
import '../../settings/application/settings_controller.dart';
import '../../workouts/presentation/workout_summary_screen.dart';
import '../domain/stats_calculator.dart';

enum _Metric { strength, weight, volume, reps }

/// Exercise details: personal records, progression charts and full history.
class ExerciseProgressScreen extends ConsumerStatefulWidget {
  const ExerciseProgressScreen({super.key, required this.exerciseId});
  final int exerciseId;

  @override
  ConsumerState<ExerciseProgressScreen> createState() => _ExerciseProgressScreenState();
}

class _ExerciseProgressScreenState extends ConsumerState<ExerciseProgressScreen> {
  _Metric _metric = _Metric.strength;

  Future<void> _delete(Exercise e) async {
    final l = context.l10n;
    final ok = await confirmDialog(context,
        title: l.deleteExerciseTitle,
        message: l.deleteExerciseMessage(e.name),
        confirmLabel: l.delete,
        destructive: true);
    if (!ok) return;
    final archived = await ref.read(exerciseRepositoryProvider).delete(e.id);
    if (!mounted) return;
    showSnack(context, archived ? l.exerciseArchived : l.exerciseDeleted);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final unit = ref.watch(settingsProvider.select((s) => s.weightUnit));
    final exercise = ref.watch(exerciseByIdProvider(widget.exerciseId));
    final workouts = ref.watch(completedWorkoutsProvider).value ?? const [];
    final records = (ref.watch(recordsProvider).value ?? const <PersonalRecord>[])
        .where((r) => r.exerciseId == widget.exerciseId)
        .toList();
    final goals = (ref.watch(goalsProvider).value ?? const <Goal>[])
        .where((g) => g.exerciseId == widget.exerciseId)
        .toList();

    return AsyncView(
      value: exercise,
      data: (e) {
        if (e == null) return Scaffold(appBar: AppBar());
        final sessions = exerciseSessions(workouts, e.id);
        final best = <RecordType, PersonalRecord>{};
        for (final r in records) {
          final cur = best[r.type];
          if (cur == null || r.value > cur.value) best[r.type] = r;
        }

        double metricOf(ExerciseSession s) => switch (_metric) {
              _Metric.strength => s.estimatedOneRepMax,
              _Metric.weight => s.maxWeight,
              _Metric.volume => s.volume,
              _Metric.reps => s.maxReps.toDouble(),
            };
        final points = [
          for (final s in sessions)
            if (metricOf(s) > 0) ChartPoint(s.date, _metric == _Metric.reps ? metricOf(s) : kgToUnit(metricOf(s), unit)),
        ];

        return Scaffold(
          appBar: AppBar(
            title: Text(e.name),
            actions: [
              IconButton(
                tooltip: l.edit,
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => ExerciseEditScreen(exercise: e))),
              ),
              IconButton(
                tooltip: l.delete,
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _delete(e),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            children: [
              Wrap(spacing: 6, runSpacing: 6, children: [
                Pill(muscleLabel(l, e.primaryMuscle), color: theme.colorScheme.primary),
                for (final m in e.secondaryMuscleList) Pill(muscleLabel(l, m)),
                Pill(equipmentLabel(l, e.equipment), color: theme.colorScheme.secondary),
                if (e.isCustom) Pill(l.custom, color: context.colors.gold),
              ]),
              if (e.description != null) ...[
                const SizedBox(height: 10),
                Text(e.description!, style: theme.textTheme.bodyMedium),
              ],
              SectionHeader(l.personalRecords),
              if (best.isEmpty)
                AppCard(child: Text(l.noRecordsForExercise))
              else
                StatGrid(children: [
                  for (final t in RecordType.values)
                    if (best[t] case final r?)
                      StatTile(
                        icon: switch (t) {
                          RecordType.estimatedOneRepMax => Icons.bolt,
                          RecordType.maxWeight => Icons.fitness_center,
                          RecordType.maxReps => Icons.repeat,
                          RecordType.bestSetVolume => Icons.scale_outlined,
                        },
                        label: recordTypeLabel(l, t),
                        value: recordValueText(t, r.value, unit),
                        caption: t == RecordType.maxReps
                            ? fmtDate(context, r.achievedAt)
                            : '${displayWeight(r.weight, unit)} × ${r.reps} · ${fmtDateShort(context, r.achievedAt)}',
                        accent: t == RecordType.estimatedOneRepMax ? context.colors.gold : null,
                      ),
                ]),
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(l.e1rmExplanation(maxRepsForEstimate),
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              ),
              SectionHeader(l.goals,
                  action: l.addGoal,
                  onAction: () => showGoalEditSheet(context, exercise: e)),
              if (goals.isEmpty)
                Text(l.noGoalsForExercise,
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant))
              else
                for (final g in goals)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: GoalTile(goal: g, exerciseName: e.name, records: records),
                  ),
              SectionHeader(l.progression),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SegmentedButton<_Metric>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(value: _Metric.strength, label: Text(l.metricStrength)),
                    ButtonSegment(value: _Metric.weight, label: Text(l.metricWeight)),
                    ButtonSegment(value: _Metric.volume, label: Text(l.metricVolume)),
                    ButtonSegment(value: _Metric.reps, label: Text(l.metricReps)),
                  ],
                  selected: {_metric},
                  onSelectionChanged: (s) => setState(() => _metric = s.first),
                ),
              ),
              const SizedBox(height: 10),
              AppCard(
                child: AppLineChart(
                  points: points,
                  color: _metric == _Metric.strength ? context.colors.gold : null,
                  valueLabel: (v) => _metric == _Metric.reps
                      ? formatNumber(v, decimals: 0)
                      : _metric == _Metric.volume
                          ? displayVolume(unitToKg(v, unit), unit)
                          : formatNumber(v, decimals: 1),
                ),
              ),
              SectionHeader(l.historyCount(sessions.length)),
              if (sessions.isEmpty)
                AppCard(child: Text(l.noHistoryForExercise))
              else
                for (var i = sessions.length - 1; i >= 0; i--)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _SessionTile(
                      session: sessions[i],
                      previous: i > 0 ? sessions[i - 1] : null,
                      unit: unit,
                    ),
                  ),
            ],
          ),
        );
      },
    );
  }
}

class _SessionTile extends StatelessWidget {
  const _SessionTile({required this.session, required this.previous, required this.unit});
  final ExerciseSession session;
  final ExerciseSession? previous;
  final WeightUnit unit;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    Trend? trend;
    if (previous != null) {
      trend = session.estimatedOneRepMax > 0 && previous!.estimatedOneRepMax > 0
          ? compareValues(session.estimatedOneRepMax, previous!.estimatedOneRepMax, tolerance: 0.25)
          : compareValues(session.volume, previous!.volume, tolerance: 0.5);
    }
    return AppCard(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => WorkoutDetailScreen(workoutId: session.workout.id))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(fmtWeekdayDate(context, session.date),
                    style: theme.textTheme.titleSmall),
              ),
              if (trend != null) TrendBadge(trend: trend),
            ],
          ),
          Text(session.workout.name,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final s in session.sets)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('${displayWeight(s.weight, unit)} × ${s.reps}',
                      style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700)),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${l.recordE1rm}: ${session.estimatedOneRepMax > 0 ? displayWeightWithUnit(session.estimatedOneRepMax, unit) : '—'}'
            '  ·  ${l.volume}: ${displayVolume(session.volume, unit)}',
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
