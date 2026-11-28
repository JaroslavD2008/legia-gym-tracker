import 'dart:math' as math;

import '../../../core/constants/enums.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utilities/date_utils.dart';
import '../../../shared/models/workout_detail.dart';

enum StatsPeriod { day, week, month, year, all }

/// The calendar range of [period] containing [anchor]. For [StatsPeriod.all]
/// the range starts at the first workout.
DateRange periodRange(StatsPeriod period, DateTime anchor, {DateTime? firstWorkout}) {
  final a = dateOnly(anchor);
  return switch (period) {
    StatsPeriod.day => DateRange(a, addDays(a, 1)),
    StatsPeriod.week => DateRange(startOfWeek(a), addDays(startOfWeek(a), 7)),
    StatsPeriod.month => DateRange(startOfMonth(a), DateTime(a.year, a.month + 1)),
    StatsPeriod.year => DateRange(startOfYear(a), DateTime(a.year + 1)),
    StatsPeriod.all => DateRange(
        dateOnly(firstWorkout ?? a), addDays(today(), 1)),
  };
}

DateTime shiftAnchor(StatsPeriod period, DateTime anchor, int delta) => switch (period) {
      StatsPeriod.day => addDays(anchor, delta),
      StatsPeriod.week => addDays(anchor, 7 * delta),
      StatsPeriod.month => DateTime(anchor.year, anchor.month + delta, 1),
      StatsPeriod.year => DateTime(anchor.year + delta, 1, 1),
      StatsPeriod.all => anchor,
    };

List<WorkoutDetail> workoutsInRange(List<WorkoutDetail> all, DateRange range) =>
    all.where((w) => range.contains(w.date)).toList();

class OverviewStats {
  const OverviewStats({
    required this.workouts,
    required this.volume,
    required this.sets,
    required this.reps,
    required this.averageDuration,
    required this.workoutsPerWeek,
  });

  final int workouts;
  final double volume;
  final int sets;
  final int reps;
  final Duration averageDuration;
  final double workoutsPerWeek;

  static const empty = OverviewStats(
      workouts: 0, volume: 0, sets: 0, reps: 0, averageDuration: Duration.zero, workoutsPerWeek: 0);
}

/// Totals for the workouts inside [range]. Workouts per week is measured over
/// the elapsed part of the range (never the future).
OverviewStats overviewStats(List<WorkoutDetail> workouts, DateRange range, {DateTime? now}) {
  final list = workoutsInRange(workouts, range);
  if (list.isEmpty) return OverviewStats.empty;
  final volume = list.fold(0.0, (a, w) => a + w.volume);
  final sets = list.fold(0, (a, w) => a + w.completedSetCount);
  final reps = list.fold(0, (a, w) => a + w.totalReps);
  final totalSeconds = list.fold(0, (a, w) => a + w.duration.inSeconds);
  final end = addDays(dateOnly(now ?? DateTime.now()), 1);
  final effectiveEnd = range.end.isBefore(end) ? range.end : end;
  final days = math.max(1, daysBetween(range.start, effectiveEnd));
  final weeks = math.max(1.0, days / 7.0);
  return OverviewStats(
    workouts: list.length,
    volume: volume,
    sets: sets,
    reps: reps,
    averageDuration: Duration(seconds: totalSeconds ~/ list.length),
    workoutsPerWeek: list.length / weeks,
  );
}

class Bucket {
  const Bucket(this.start, this.value, {this.count = 0});
  final DateTime start;
  final double value;
  final int count;
}

enum BucketSize { day, month, year }

/// Training volume over the period, bucketed by day (week/month), month
/// (year/all) or year (very long histories).
(BucketSize, List<Bucket>) volumeBuckets(
    StatsPeriod period, DateRange range, List<WorkoutDetail> workouts) {
  final size = switch (period) {
    StatsPeriod.day || StatsPeriod.week || StatsPeriod.month => BucketSize.day,
    StatsPeriod.year => BucketSize.month,
    StatsPeriod.all => range.lengthInDays > 365 * 3
        ? BucketSize.year
        : (range.lengthInDays > 62 ? BucketSize.month : BucketSize.day),
  };
  DateTime keyOf(DateTime d) => switch (size) {
        BucketSize.day => dateOnly(d),
        BucketSize.month => startOfMonth(d),
        BucketSize.year => startOfYear(d),
      };
  DateTime next(DateTime d) => switch (size) {
        BucketSize.day => addDays(d, 1),
        BucketSize.month => DateTime(d.year, d.month + 1),
        BucketSize.year => DateTime(d.year + 1),
      };
  final values = <DateTime, double>{};
  final counts = <DateTime, int>{};
  for (final w in workoutsInRange(workouts, range)) {
    final k = keyOf(w.date);
    values[k] = (values[k] ?? 0) + w.volume;
    counts[k] = (counts[k] ?? 0) + 1;
  }
  final buckets = <Bucket>[];
  for (var d = keyOf(range.start); d.isBefore(range.end); d = next(d)) {
    buckets.add(Bucket(d, values[d] ?? 0, count: counts[d] ?? 0));
  }
  return (size, buckets);
}

/// Workouts per week for the last [weeks] weeks (oldest first).
List<Bucket> weeklyFrequency(List<WorkoutDetail> workouts, DateTime now, {int weeks = 12}) {
  final thisWeek = startOfWeek(now);
  final result = <Bucket>[];
  for (var i = weeks - 1; i >= 0; i--) {
    final start = addDays(thisWeek, -7 * i);
    final range = DateRange(start, addDays(start, 7));
    final list = workoutsInRange(workouts, range);
    result.add(Bucket(start, list.length.toDouble(), count: list.length));
  }
  return result;
}

/// Workouts and volume per month for the last [months] months.
List<Bucket> monthlyActivity(List<WorkoutDetail> workouts, DateTime now, {int months = 12}) {
  final result = <Bucket>[];
  for (var i = months - 1; i >= 0; i--) {
    final start = DateTime(now.year, now.month - i);
    final range = DateRange(start, DateTime(start.year, start.month + 1));
    final list = workoutsInRange(workouts, range);
    result.add(Bucket(start, list.fold(0.0, (a, w) => a + w.volume), count: list.length));
  }
  return result;
}

class MuscleStat {
  const MuscleStat(this.muscle, this.sets, this.workouts);
  final MuscleGroup muscle;
  final int sets;
  final int workouts;
}

/// Completed sets per primary muscle group (most trained first).
List<MuscleStat> muscleStats(List<WorkoutDetail> workouts) {
  final sets = <MuscleGroup, int>{};
  final days = <MuscleGroup, int>{};
  for (final w in workouts) {
    final hit = <MuscleGroup>{};
    for (final e in w.exercises) {
      final n = e.completedSets.length;
      if (n == 0) continue;
      sets[e.exercise.primaryMuscle] = (sets[e.exercise.primaryMuscle] ?? 0) + n;
      hit.add(e.exercise.primaryMuscle);
    }
    for (final m in hit) {
      days[m] = (days[m] ?? 0) + 1;
    }
  }
  final list = [for (final m in sets.keys) MuscleStat(m, sets[m]!, days[m] ?? 0)]
    ..sort((a, b) => b.sets.compareTo(a.sets));
  return list;
}

/// One session of a single exercise.
class ExerciseSession {
  const ExerciseSession({
    required this.workout,
    required this.sets,
    required this.maxWeight,
    required this.estimatedOneRepMax,
    required this.volume,
    required this.maxReps,
    required this.totalReps,
  });

  final Workout workout;
  final List<WorkoutSet> sets;
  final double maxWeight;
  final double estimatedOneRepMax;
  final double volume;
  final int maxReps;
  final int totalReps;

  DateTime get date => workout.startedAt;
}

/// All sessions of [exerciseId], oldest first.
List<ExerciseSession> exerciseSessions(List<WorkoutDetail> workouts, int exerciseId) {
  final result = <ExerciseSession>[];
  for (final w in workouts) {
    for (final e in w.exercises) {
      if (e.exercise.id != exerciseId || e.completedSets.isEmpty) continue;
      result.add(ExerciseSession(
        workout: w.workout,
        sets: e.completedSets,
        maxWeight: e.maxWeight,
        estimatedOneRepMax: e.bestEstimatedOneRepMax,
        volume: e.volume,
        maxReps: e.maxReps,
        totalReps: e.completedSets.fold(0, (a, s) => a + s.reps),
      ));
    }
  }
  result.sort((a, b) => a.date.compareTo(b.date));
  return result;
}
