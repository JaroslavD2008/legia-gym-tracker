import 'dart:math' as math;

import '../../core/database/app_database.dart';
import '../../core/utilities/strength.dart';

/// A workout with its exercises and sets, as loaded from the database.
class WorkoutDetail {
  const WorkoutDetail({required this.workout, required this.exercises});

  final Workout workout;
  final List<WorkoutExerciseDetail> exercises;

  int get id => workout.id;
  DateTime get date => workout.startedAt;

  Duration get duration {
    final end = workout.endedAt ?? DateTime.now();
    final d = end.difference(workout.startedAt);
    return d.isNegative ? Duration.zero : d;
  }

  Iterable<WorkoutSet> get completedSets =>
      exercises.expand((e) => e.completedSets);

  int get completedSetCount => completedSets.length;

  int get totalReps => completedSets.fold(0, (a, s) => a + s.reps);

  double get volume =>
      completedSets.fold(0.0, (a, s) => a + setVolume(s.weight, s.reps));

  WorkoutExerciseDetail? exerciseById(int exerciseId) {
    for (final e in exercises) {
      if (e.exercise.id == exerciseId) return e;
    }
    return null;
  }
}

class WorkoutExerciseDetail {
  const WorkoutExerciseDetail(
      {required this.entry, required this.exercise, required this.sets});

  final WorkoutExercise entry;
  final Exercise exercise;
  final List<WorkoutSet> sets;

  List<WorkoutSet> get completedSets =>
      sets.where((s) => s.completed && (s.reps > 0 || s.weight > 0)).toList();

  double get volume =>
      completedSets.fold(0.0, (a, s) => a + setVolume(s.weight, s.reps));

  double get bestEstimatedOneRepMax => completedSets.fold(
      0.0, (a, s) => math.max(a, estimateOneRepMax(s.weight, s.reps)));

  double get maxWeight =>
      completedSets.fold(0.0, (a, s) => s.reps > 0 ? math.max(a, s.weight) : a);

  int get maxReps => completedSets.fold(0, (a, s) => math.max(a, s.reps));
}

/// What the user did the last time they performed an exercise.
class PreviousPerformance {
  const PreviousPerformance(
      {required this.workout, required this.detail});

  final Workout workout;
  final WorkoutExerciseDetail detail;

  DateTime get date => workout.startedAt;
  List<WorkoutSet> get sets => detail.completedSets;
}

/// Finds the most recent completed performance of [exerciseId] before
/// [before], ignoring [excludeWorkoutId]. [history] may be in any order.
/// Works across all templates — it only cares about the exercise.
PreviousPerformance? findPreviousPerformance(
  List<WorkoutDetail> history,
  int exerciseId, {
  DateTime? before,
  int? excludeWorkoutId,
}) {
  PreviousPerformance? best;
  for (final w in history) {
    if (w.workout.status.name != 'completed') continue;
    if (w.id == excludeWorkoutId) continue;
    if (before != null && !w.date.isBefore(before)) continue;
    final ex = w.exerciseById(exerciseId);
    if (ex == null || ex.completedSets.isEmpty) continue;
    if (best == null || w.date.isAfter(best.date)) {
      best = PreviousPerformance(workout: w.workout, detail: ex);
    }
  }
  return best;
}

/// Overall comparison of an exercise against its previous performance.
/// Uses best estimated strength when available, otherwise volume / reps.
Trend? compareExerciseToPrevious(
    WorkoutExerciseDetail current, PreviousPerformance? previous) {
  if (previous == null || current.completedSets.isEmpty) return null;
  final cur = current.bestEstimatedOneRepMax;
  final prev = previous.detail.bestEstimatedOneRepMax;
  if (cur > 0 && prev > 0) {
    final t = compareValues(cur, prev, tolerance: 0.25);
    if (t != Trend.maintained) return t;
  }
  final cv = current.volume;
  final pv = previous.detail.volume;
  if (cv > 0 || pv > 0) return compareValues(cv, pv, tolerance: 0.5);
  return compareValues(
      current.maxReps.toDouble(), previous.detail.maxReps.toDouble());
}
