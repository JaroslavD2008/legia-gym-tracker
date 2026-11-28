import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/enums.dart';
import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utilities/units.dart';
import '../../../shared/labels.dart';
import '../../../shared/models/workout_detail.dart';
import '../../../shared/widgets/common.dart';
import '../../settings/application/settings_controller.dart';
import '../../workouts/application/workout_launcher.dart';
import '../../workouts/presentation/active_workout_screen.dart';
import 'compare_screen.dart';

class WorkoutDetailScreen extends ConsumerWidget {
  const WorkoutDetailScreen({super.key, required this.workoutId});
  final int workoutId;

  Future<void> _delete(BuildContext context, WidgetRef ref, WorkoutDetail w) async {
    final l = context.l10n;
    final ok = await confirmDialog(context,
        title: l.deleteWorkoutTitle,
        message: l.deleteWorkoutMessage,
        confirmLabel: l.delete,
        destructive: true);
    if (!ok) return;
    if (context.mounted) Navigator.pop(context);
    await ref.read(workoutRepositoryProvider).deleteWorkout(w.id);
  }

  Future<void> _compare(BuildContext context, WidgetRef ref, WorkoutDetail w) async {
    final l = context.l10n;
    final all = ref.read(completedWorkoutsProvider).value ?? const <WorkoutDetail>[];
    final others = all.where((x) => x.id != w.id).toList()
      ..sort((a, b) {
        // Same template first, then most recent.
        final sa = a.workout.templateId == w.workout.templateId && w.workout.templateId != null;
        final sb = b.workout.templateId == w.workout.templateId && w.workout.templateId != null;
        if (sa != sb) return sa ? -1 : 1;
        return b.date.compareTo(a.date);
      });
    if (others.isEmpty) {
      showSnack(context, l.nothingToCompare);
      return;
    }
    final other = await showModalBottomSheet<WorkoutDetail>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        builder: (ctx, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            Text(l.compareWith, style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 8),
            for (final o in others.take(60))
              ListTile(
                title: Text(o.workout.name),
                subtitle: Text(fmtDateTime(ctx, o.date)),
                onTap: () => Navigator.pop(ctx, o),
              ),
          ],
        ),
      ),
    );
    if (other != null && context.mounted) {
      Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => CompareScreen(leftId: other.date.isBefore(w.date) ? other.id : w.id,
              rightId: other.date.isBefore(w.date) ? w.id : other.id)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final unit = ref.watch(settingsProvider.select((s) => s.weightUnit));
    final async = ref.watch(workoutDetailProvider(workoutId));
    final history = ref.watch(completedWorkoutsProvider).value ?? const <WorkoutDetail>[];
    final records = ref.watch(recordsProvider).value ?? const [];

    return AsyncView(
      value: async,
      data: (w) {
        if (w == null) return Scaffold(appBar: AppBar());
        final prs = records.where((r) => r.workoutId == w.id && r.previousValue != null).toList();
        return Scaffold(
          appBar: AppBar(
            title: Text(w.workout.name),
            actions: [
              IconButton(
                tooltip: l.edit,
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => ActiveWorkoutScreen(workoutId: w.id))),
              ),
              PopupMenuButton<String>(
                onSelected: (a) {
                  switch (a) {
                    case 'repeat':
                      startWorkout(context, ref, repeatWorkoutId: w.id);
                    case 'compare':
                      _compare(context, ref, w);
                    case 'delete':
                      _delete(context, ref, w);
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(value: 'repeat', child: Text(l.repeatWorkout)),
                  PopupMenuItem(value: 'compare', child: Text(l.compare)),
                  PopupMenuItem(value: 'delete', child: Text(l.delete)),
                ],
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            children: [
              Text(fmtDateTime(context, w.date),
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              const SizedBox(height: 12),
              StatGrid(children: [
                StatTile(icon: Icons.timer_outlined, label: l.duration, value: formatDuration(w.duration)),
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
                    icon: Icons.military_tech,
                    label: l.records,
                    value: '${prs.where((p) => p.type == RecordType.estimatedOneRepMax || p.type == RecordType.maxWeight).length}',
                    accent: context.colors.gold),
              ]),
              if (w.workout.notes != null) ...[
                const SizedBox(height: 12),
                AppCard(child: Text(w.workout.notes!)),
              ],
              const SizedBox(height: 12),
              FilledButton.tonalIcon(
                onPressed: () => startWorkout(context, ref, repeatWorkoutId: w.id),
                icon: const Icon(Icons.replay),
                label: Text(l.repeatWorkout),
              ),
              SectionHeader(l.exercises),
              for (final e in w.exercises)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _ExerciseBlock(
                    detail: e,
                    previous: findPreviousPerformance(history, e.exercise.id,
                        before: w.date, excludeWorkoutId: w.id),
                    unit: unit,
                    prTypes: prs.where((p) => p.exerciseId == e.exercise.id).map((p) => p.type).toSet(),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _ExerciseBlock extends StatelessWidget {
  const _ExerciseBlock(
      {required this.detail, required this.previous, required this.unit, required this.prTypes});
  final WorkoutExerciseDetail detail;
  final PreviousPerformance? previous;
  final WeightUnit unit;
  final Set<RecordType> prTypes;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final trend = compareExerciseToPrevious(detail, previous);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(detail.exercise.name, style: theme.textTheme.titleMedium)),
              if (prTypes.contains(RecordType.estimatedOneRepMax) || prTypes.contains(RecordType.maxWeight))
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Pill(l.pr, icon: Icons.military_tech, color: context.colors.gold),
                ),
              if (trend != null) TrendBadge(trend: trend),
            ],
          ),
          if (detail.entry.skipped)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Pill(l.skipped, color: context.colors.danger),
            )
          else ...[
            const SizedBox(height: 8),
            for (var i = 0; i < detail.completedSets.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    SizedBox(
                        width: 28,
                        child: Text('${i + 1}',
                            style: theme.textTheme.bodySmall
                                ?.copyWith(color: theme.colorScheme.onSurfaceVariant))),
                    Expanded(
                      child: Text(
                        '${displayWeightWithUnit(detail.completedSets[i].weight, unit)} × ${detail.completedSets[i].reps}',
                        style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    if (previous != null && i < previous!.sets.length)
                      Text(
                        '${displayWeight(previous!.sets[i].weight, unit)} × ${previous!.sets[i].reps}',
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                  ],
                ),
              ),
            if (previous != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(l.comparedWith(fmtDate(context, previous!.date)),
                    style: theme.textTheme.labelSmall
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              ),
          ],
          if (detail.entry.notes != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(detail.entry.notes!,
                  style: theme.textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic)),
            ),
        ],
      ),
    );
  }
}
