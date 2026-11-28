import '../../../core/constants/enums.dart';
import '../../../core/utilities/strength.dart';
import '../../../shared/models/workout_detail.dart';

/// A moment where a personal record was set or improved.
class RecordEvent {
  const RecordEvent({
    required this.exerciseId,
    required this.type,
    required this.value,
    required this.previousValue,
    required this.weight,
    required this.reps,
    required this.workoutId,
    required this.achievedAt,
  });

  final int exerciseId;
  final RecordType type;
  final double value;

  /// Value of the record that was beaten; null for the first ever record.
  final double? previousValue;
  final double weight;
  final int reps;
  final int workoutId;
  final DateTime achievedAt;
}

/// Replays the full workout history chronologically and emits an event each
/// time a record improves.
///
/// Rules (kept deliberately simple and explainable):
/// * Heaviest weight: any completed set with ≥1 rep and weight > 0.
/// * Estimated 1RM ("strength"): Epley, only sets of 1–12 reps. A heavier set
///   with far fewer reps only counts here if it really implies more strength.
/// * Max reps: most reps in one set (any weight, including bodyweight).
/// * Best set volume: weight × reps in one set.
/// Only one event per exercise/type/workout is emitted — the best set.
List<RecordEvent> calculateRecords(List<WorkoutDetail> history) {
  final sorted = history
      .where((w) => w.workout.status == WorkoutStatus.completed)
      .toList()
    ..sort((a, b) {
      final c = a.date.compareTo(b.date);
      return c != 0 ? c : a.id.compareTo(b.id);
    });

  final best = <(int, RecordType), double>{};
  final events = <RecordEvent>[];

  for (final w in sorted) {
    for (final ex in w.exercises) {
      final exerciseId = ex.exercise.id;
      // Best candidate in this workout per type.
      final candidates = <RecordType, (double, double, int)>{};
      void consider(RecordType t, double value, double weight, int reps) {
        if (value <= 0) return;
        final c = candidates[t];
        if (c == null || value > c.$1) candidates[t] = (value, weight, reps);
      }

      for (final s in ex.completedSets) {
        if (s.reps <= 0) continue;
        if (s.weight > 0) consider(RecordType.maxWeight, s.weight, s.weight, s.reps);
        consider(RecordType.estimatedOneRepMax,
            estimateOneRepMax(s.weight, s.reps), s.weight, s.reps);
        consider(RecordType.maxReps, s.reps.toDouble(), s.weight, s.reps);
        consider(RecordType.bestSetVolume, setVolume(s.weight, s.reps), s.weight, s.reps);
      }

      for (final entry in candidates.entries) {
        final key = (exerciseId, entry.key);
        final prev = best[key];
        final (value, weight, reps) = entry.value;
        if (prev == null || value > prev + 0.001) {
          best[key] = value;
          events.add(RecordEvent(
            exerciseId: exerciseId,
            type: entry.key,
            value: value,
            previousValue: prev,
            weight: weight,
            reps: reps,
            workoutId: w.id,
            achievedAt: w.date,
          ));
        }
      }
    }
  }
  return events;
}

/// Current best per exercise and type from a list of events.
Map<(int, RecordType), RecordEvent> currentRecords(Iterable<RecordEvent> events) {
  final map = <(int, RecordType), RecordEvent>{};
  for (final e in events) {
    final k = (e.exerciseId, e.type);
    final cur = map[k];
    if (cur == null || e.value > cur.value) map[k] = e;
  }
  return map;
}
