import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/enums.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utilities/units.dart';
import '../../../../shared/labels.dart';
import '../../../../shared/models/workout_detail.dart';
import '../../../../shared/widgets/common.dart';
import '../../../progress/presentation/exercise_progress_screen.dart';
import '../../../rest_timer/application/rest_timer_controller.dart';
import '../../../settings/application/settings_controller.dart';
import '../../../templates/presentation/template_edit_screen.dart';
import 'set_row.dart';

/// Card for one exercise in the workout editor, with the previous workout's
/// performance shown directly above the current sets.
class ExerciseCard extends ConsumerWidget {
  const ExerciseCard({
    super.key,
    required this.workoutId,
    required this.detail,
    required this.previous,
    required this.isFirst,
    required this.isLast,
    required this.isActiveWorkout,
  });

  final int workoutId;
  final WorkoutExerciseDetail detail;
  final PreviousPerformance? previous;
  final bool isFirst;
  final bool isLast;
  final bool isActiveWorkout;

  Future<void> _menu(BuildContext context, WidgetRef ref, String action) async {
    final l = context.l10n;
    final repo = ref.read(workoutRepositoryProvider);
    final entry = detail.entry;
    switch (action) {
      case 'notes':
        final v = await textInputDialog(context,
            title: l.exerciseNotes,
            initial: entry.notes,
            maxLines: 3,
            maxLength: 300,
            allowEmpty: true);
        if (v != null) await repo.updateExerciseNotes(entry.id, v);
      case 'rest':
        final v = await showModalBottomSheet<int?>(
          context: context,
          builder: (ctx) => SafeArea(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final r in restOptions)
                  ListTile(
                    title: Text(r == null ? l.restDefault : l.restSeconds(r)),
                    trailing: entry.restSeconds == r ? const Icon(Icons.check) : null,
                    onTap: () => Navigator.pop(ctx, r ?? -1),
                  ),
              ],
            ),
          ),
        );
        if (v != null) await repo.updateExerciseRest(entry.id, v < 0 ? null : v);
      case 'skip':
        await repo.setSkipped(entry.id, !entry.skipped);
      case 'up':
        await repo.moveExercise(workoutId, entry.id, -1);
      case 'down':
        await repo.moveExercise(workoutId, entry.id, 1);
      case 'history':
        if (context.mounted) {
          Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => ExerciseProgressScreen(exerciseId: detail.exercise.id)));
        }
      case 'remove':
        await repo.removeExercise(entry.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final unit = ref.watch(settingsProvider.select((s) => s.weightUnit));
    final repo = ref.read(workoutRepositoryProvider);
    final entry = detail.entry;
    final trend = compareExerciseToPrevious(detail, previous);
    final prevSets = previous?.sets ?? const <WorkoutSet>[];

    final header = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(detail.exercise.name,
                  style: theme.textTheme.titleLarge?.copyWith(
                      decoration: entry.skipped ? TextDecoration.lineThrough : null)),
              const SizedBox(height: 2),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                      '${muscleLabel(l, detail.exercise.primaryMuscle)} · ${equipmentLabel(l, detail.exercise.equipment)}',
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                  if (entry.skipped) Pill(l.skipped, color: context.colors.danger),
                  if (trend != null) TrendBadge(trend: trend),
                ],
              ),
            ],
          ),
        ),
        PopupMenuButton<String>(
          onSelected: (a) => _menu(context, ref, a),
          itemBuilder: (_) => [
            PopupMenuItem(value: 'notes', child: Text(l.exerciseNotes)),
            PopupMenuItem(value: 'rest', child: Text(l.restTime)),
            PopupMenuItem(value: 'skip', child: Text(entry.skipped ? l.unskip : l.skipExercise)),
            if (!isFirst) PopupMenuItem(value: 'up', child: Text(l.moveUp)),
            if (!isLast) PopupMenuItem(value: 'down', child: Text(l.moveDown)),
            PopupMenuItem(value: 'history', child: Text(l.viewHistory)),
            PopupMenuItem(value: 'remove', child: Text(l.remove)),
          ],
        ),
      ],
    );

    if (entry.skipped) {
      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            header,
            TextButton.icon(
              onPressed: () => repo.setSkipped(entry.id, false),
              icon: const Icon(Icons.undo),
              label: Text(l.unskip),
            ),
          ],
        ),
      );
    }

    return AppCard(
      padding: const EdgeInsets.fromLTRB(12, 14, 4, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: const EdgeInsets.only(left: 4), child: header),
          const SizedBox(height: 10),
          _PreviousBlock(previous: previous, unit: unit),
          if (entry.notes != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 8, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.sticky_note_2_outlined,
                      size: 16, color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(entry.notes!,
                        style: theme.textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic)),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Row(
              children: [
                SizedBox(width: 34, child: Text(l.setShort, textAlign: TextAlign.center, style: _hdr(theme))),
                Expanded(flex: 5, child: Text(l.previous, textAlign: TextAlign.center, style: _hdr(theme))),
                const SizedBox(width: 6),
                Expanded(flex: 4, child: Text(unitLabel(unit).toUpperCase(), textAlign: TextAlign.center, style: _hdr(theme))),
                const SizedBox(width: 18),
                Expanded(flex: 3, child: Text(l.repsShort.toUpperCase(), textAlign: TextAlign.center, style: _hdr(theme))),
                const SizedBox(width: 58),
              ],
            ),
          ),
          const SizedBox(height: 4),
          for (var i = 0; i < detail.sets.length; i++)
            Padding(
              padding: const EdgeInsets.only(right: 8, bottom: 4),
              child: Dismissible(
                key: ValueKey('set-${detail.sets[i].id}'),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  decoration: BoxDecoration(
                    color: context.colors.danger.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.delete_outline, color: context.colors.danger),
                ),
                onDismissed: (_) => repo.deleteSet(detail.sets[i]),
                child: SetRow(
                  key: ValueKey(detail.sets[i].id),
                  set: detail.sets[i],
                  index: i,
                  unit: unit,
                  previous: i < prevSets.length ? prevSets[i] : null,
                  targetReps: entry.targetReps,
                  onChanged: (w, r) => repo.updateSet(detail.sets[i].id, weight: w, reps: r),
                  onToggle: (done, w, r) async {
                    await repo.updateSet(detail.sets[i].id, weight: w, reps: r);
                    await repo.setCompleted(detail.sets[i].id, done);
                    final settings = ref.read(settingsProvider);
                    if (done && isActiveWorkout && settings.autoStartRestTimer) {
                      ref
                          .read(restTimerProvider.notifier)
                          .start(entry.restSeconds ?? settings.defaultRestSeconds);
                    }
                  },
                  onCopyPrevious: i < prevSets.length
                      ? () => repo.updateSet(detail.sets[i].id,
                          weight: prevSets[i].weight, reps: prevSets[i].reps)
                      : null,
                ),
              ),
            ),
          Row(
            children: [
              TextButton.icon(
                onPressed: () => repo.addSet(entry.id),
                icon: const Icon(Icons.add),
                label: Text(l.addSet),
              ),
              if (prevSets.length > detail.sets.length)
                TextButton.icon(
                  onPressed: () {
                    final p = prevSets[detail.sets.length];
                    repo.addSet(entry.id, values: (weight: p.weight, reps: p.reps));
                  },
                  icon: const Icon(Icons.content_copy, size: 18),
                  label: Text(l.copyPreviousSet),
                ),
            ],
          ),
        ],
      ),
    );
  }

  TextStyle? _hdr(ThemeData theme) => theme.textTheme.labelSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant, fontWeight: FontWeight.w800, letterSpacing: 0.8);
}

class _PreviousBlock extends StatelessWidget {
  const _PreviousBlock({required this.previous, required this.unit});
  final PreviousPerformance? previous;
  final WeightUnit unit;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final p = previous;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.secondary.withValues(alpha: 0.25)),
      ),
      child: p == null
          ? Row(children: [
              Icon(Icons.auto_awesome, size: 16, color: theme.colorScheme.secondary),
              const SizedBox(width: 8),
              Expanded(child: Text(l.firstTimeExercise, style: theme.textTheme.bodySmall)),
            ])
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.history, size: 16, color: theme.colorScheme.secondary),
                    const SizedBox(width: 6),
                    Text(l.lastTime(fmtWeekdayDate(context, p.date)),
                        style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.secondary, fontWeight: FontWeight.w800)),
                  ],
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (var i = 0; i < p.sets.length; i++)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${i + 1}: ${displayWeightWithUnit(p.sets[i].weight, unit)} × ${p.sets[i].reps}',
                          style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                  ],
                ),
              ],
            ),
    );
  }
}
