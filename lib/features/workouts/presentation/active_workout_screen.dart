import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/enums.dart';
import '../../../core/providers.dart';
import '../../../core/utilities/units.dart';
import '../../../shared/labels.dart';
import '../../../shared/models/workout_detail.dart';
import '../../../shared/widgets/common.dart';
import '../../exercises/presentation/exercise_library_screen.dart';
import '../../rest_timer/application/rest_timer_controller.dart';
import '../../rest_timer/presentation/rest_timer_widgets.dart';
import '../data/workout_repository.dart';
import 'widgets/exercise_card.dart';
import 'workout_summary_screen.dart';

/// Workout tracking. Used both for the active workout and for editing a
/// completed workout from history (every change is saved immediately).
class ActiveWorkoutScreen extends ConsumerStatefulWidget {
  const ActiveWorkoutScreen({super.key, required this.workoutId});
  final int workoutId;

  @override
  ConsumerState<ActiveWorkoutScreen> createState() => _ActiveWorkoutScreenState();
}

class _ActiveWorkoutScreenState extends ConsumerState<ActiveWorkoutScreen> {
  Timer? _clock;
  bool _closing = false;
  bool _wasCompleted = false;
  late final WorkoutRepository _repo;

  @override
  void initState() {
    super.initState();
    _repo = ref.read(workoutRepositoryProvider);
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && !_wasCompleted) setState(() {});
    });
  }

  @override
  void dispose() {
    _clock?.cancel();
    if (_wasCompleted) {
      // History edit: rebuild records from the corrected data.
      _repo.commitHistoryEdit();
    }
    super.dispose();
  }

  Future<void> _addExercises() async {
    final picked = await pickExercises(context);
    if (picked == null) return;
    final repo = ref.read(workoutRepositoryProvider);
    for (final e in picked) {
      await repo.addExercise(widget.workoutId, e.id);
    }
  }

  Future<void> _rename(WorkoutDetail w) async {
    final l = context.l10n;
    final v = await textInputDialog(context,
        title: l.renameWorkout, initial: w.workout.name, maxLength: 60);
    if (v != null) await ref.read(workoutRepositoryProvider).rename(w.id, v);
  }

  Future<void> _notes(WorkoutDetail w) async {
    final l = context.l10n;
    final v = await textInputDialog(context,
        title: l.workoutNotes,
        initial: w.workout.notes,
        maxLines: 4,
        maxLength: 500,
        allowEmpty: true);
    if (v != null) await ref.read(workoutRepositoryProvider).updateNotes(w.id, v);
  }

  Future<void> _editTimes(WorkoutDetail w) async {
    final start = w.workout.startedAt;
    final date = await showDatePicker(
      context: context,
      initialDate: start,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(start));
    if (time == null || !mounted) return;
    final duration = await _pickDuration(w.duration);
    if (duration == null) return;
    final newStart = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    await ref
        .read(workoutRepositoryProvider)
        .updateTimes(w.id, newStart, newStart.add(duration));
  }

  Future<Duration?> _pickDuration(Duration initial) async {
    final l = context.l10n;
    var minutes = initial.inMinutes.clamp(1, 600);
    return showDialog<Duration>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(l.duration),
          content: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                  onPressed: () => setLocal(() => minutes = (minutes - 5).clamp(1, 600)),
                  icon: const Icon(Icons.remove)),
              Text(l.minutesValue(minutes), style: Theme.of(ctx).textTheme.titleLarge),
              IconButton(
                  onPressed: () => setLocal(() => minutes = (minutes + 5).clamp(1, 600)),
                  icon: const Icon(Icons.add)),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(64, 44)),
              onPressed: () => Navigator.pop(ctx, Duration(minutes: minutes)),
              child: Text(l.save),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _cancelWorkout(WorkoutDetail w) async {
    final l = context.l10n;
    final ok = await confirmDialog(context,
        title: l.cancelWorkoutTitle,
        message: l.cancelWorkoutMessage,
        confirmLabel: l.discardWorkout,
        destructive: true);
    if (!ok) return;
    _closing = true;
    ref.read(restTimerProvider.notifier).reset();
    await ref.read(workoutRepositoryProvider).cancel(w.id);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _finish(WorkoutDetail w) async {
    final l = context.l10n;
    FocusScope.of(context).unfocus();
    // Give pending debounced writes a moment to land.
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    final fresh = await ref.read(workoutRepositoryProvider).getWorkout(w.id) ?? w;
    final active = fresh.exercises.where((e) => !e.entry.skipped);
    final done = active.expand((e) => e.sets).where((s) => s.completed && s.reps > 0).length;
    final unchecked = active.expand((e) => e.sets).where((s) => !s.completed && s.reps > 0).length;

    var includeUnchecked = false;
    if (done == 0 && unchecked == 0) {
      if (!mounted) return;
      final discard = await confirmDialog(context,
          title: l.nothingLoggedTitle,
          message: l.nothingLoggedMessage,
          confirmLabel: l.discardWorkout,
          destructive: true);
      if (discard) {
        _closing = true;
        await ref.read(workoutRepositoryProvider).cancel(w.id);
        if (mounted) Navigator.pop(context);
      }
      return;
    }
    if (unchecked > 0) {
      if (!mounted) return;
      final choice = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l.uncheckedSetsTitle),
          content: Text(l.uncheckedSetsMessage(unchecked)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.keepTraining)),
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.discardThem)),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(64, 44)),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l.countThem),
            ),
          ],
        ),
      );
      if (choice == null) return;
      includeUnchecked = choice;
    }
    _closing = true;
    ref.read(restTimerProvider.notifier).reset();
    final result = await ref
        .read(workoutRepositoryProvider)
        .finish(w.id, includeUnchecked: includeUnchecked);
    HapticFeedback.heavyImpact();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute(
      builder: (_) => WorkoutSummaryScreen(workoutId: result.workoutId, newRecords: result.newRecords),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final async = ref.watch(workoutDetailProvider(widget.workoutId));
    final history = ref.watch(completedWorkoutsProvider).value ?? const <WorkoutDetail>[];

    final w = async.value;
    if (async.hasValue && w == null) {
      // Workout was cancelled or deleted.
      if (!_closing) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && Navigator.canPop(context)) Navigator.pop(context);
        });
      }
      return const Scaffold();
    }
    if (w == null) {
      return Scaffold(appBar: AppBar(), body: AsyncView(value: async, data: (_) => const SizedBox()));
    }
    final isActive = w.workout.status == WorkoutStatus.active;
    _wasCompleted = !isActive;

    final doneSets = w.completedSetCount;
    final totalSets = w.exercises.where((e) => !e.entry.skipped).fold(0, (a, e) => a + e.sets.length);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: InkWell(
          onTap: () => _rename(w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(w.workout.name, maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(
                isActive
                    ? '${formatClock(w.duration)} · ${l.setsProgress(doneSets, totalSets)}'
                    : '${l.editingHistory} · ${fmtDateTime(context, w.date)}',
                style: theme.textTheme.bodySmall?.copyWith(
                    color: isActive ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()]),
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            tooltip: l.restTimer,
            icon: const Icon(Icons.timer_outlined),
            onPressed: () => showRestTimerSheet(context),
          ),
          PopupMenuButton<String>(
            onSelected: (a) {
              switch (a) {
                case 'rename':
                  _rename(w);
                case 'notes':
                  _notes(w);
                case 'times':
                  _editTimes(w);
                case 'cancel':
                  _cancelWorkout(w);
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'rename', child: Text(l.renameWorkout)),
              PopupMenuItem(value: 'notes', child: Text(l.workoutNotes)),
              if (!isActive) PopupMenuItem(value: 'times', child: Text(l.editDateAndDuration)),
              if (isActive) PopupMenuItem(value: 'cancel', child: Text(l.cancelWorkout)),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton(
              style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 40), padding: const EdgeInsets.symmetric(horizontal: 18)),
              onPressed: isActive ? () => _finish(w) : () => Navigator.pop(context),
              child: Text(isActive ? l.finish : l.done),
            ),
          ),
        ],
        bottom: isActive
            ? PreferredSize(
                preferredSize: const Size.fromHeight(3),
                child: LinearProgressIndicator(
                  value: totalSets == 0 ? 0 : doneSets / totalSets,
                  minHeight: 3,
                  backgroundColor: Colors.transparent,
                ),
              )
            : null,
      ),
      bottomNavigationBar: const RestTimerBar(),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_exercise',
        onPressed: _addExercises,
        icon: const Icon(Icons.add),
        label: Text(l.addExercise),
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        behavior: HitTestBehavior.translucent,
        child: w.exercises.isEmpty
            ? EmptyState(
                icon: Icons.fitness_center,
                title: l.noExercisesYet,
                message: l.noExercisesYetHint,
                actionLabel: l.addExercise,
                onAction: _addExercises,
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 120),
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                itemCount: w.exercises.length + (w.workout.notes != null ? 1 : 0),
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, i) {
                  if (w.workout.notes != null) {
                    if (i == 0) {
                      return AppCard(
                        onTap: () => _notes(w),
                        child: Row(children: [
                          const Icon(Icons.notes, size: 18),
                          const SizedBox(width: 10),
                          Expanded(child: Text(w.workout.notes!)),
                        ]),
                      );
                    }
                    i--;
                  }
                  final e = w.exercises[i];
                  final prev = findPreviousPerformance(history, e.exercise.id,
                      before: w.date, excludeWorkoutId: w.id);
                  return ExerciseCard(
                    key: ValueKey(e.entry.id),
                    workoutId: w.id,
                    detail: e,
                    previous: prev,
                    isFirst: i == 0,
                    isLast: i == w.exercises.length - 1,
                    isActiveWorkout: isActive,
                  );
                },
              ),
      ),
    );
  }
}
