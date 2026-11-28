import 'package:drift/drift.dart';

import '../../../core/constants/enums.dart';
import '../../../core/database/app_database.dart';
import '../../../shared/models/workout_detail.dart';
import '../domain/record_calculator.dart';

class RecordsRepository {
  RecordsRepository(this._db);
  final AppDatabase _db;

  Stream<List<PersonalRecord>> watchAll() => (_db.select(_db.personalRecords)
        ..orderBy([(r) => OrderingTerm.desc(r.achievedAt), (r) => OrderingTerm.desc(r.id)]))
      .watch();

  Stream<List<Goal>> watchGoals() => (_db.select(_db.goals)
        ..orderBy([(g) => OrderingTerm.desc(g.createdAt)]))
      .watch();

  /// Rebuilds the personal record table from workout history in a single
  /// transaction and updates goal achievement. Returns all events.
  Future<List<RecordEvent>> recompute() async {
    final history = await _loadHistory();
    final events = calculateRecords(history);
    await _db.transaction(() async {
      await _db.delete(_db.personalRecords).go();
      await _db.batch((b) {
        b.insertAll(_db.personalRecords, [
          for (final e in events)
            PersonalRecordsCompanion.insert(
              exerciseId: e.exerciseId,
              type: e.type,
              value: e.value,
              previousValue: Value(e.previousValue),
              weight: e.weight,
              reps: e.reps,
              workoutId: e.workoutId,
              achievedAt: e.achievedAt,
            ),
        ]);
      });
      final goals = await _db.select(_db.goals).get();
      for (final g in goals) {
        final achieved = goalAchievedAt(g, events);
        if (achieved != g.achievedAt) {
          await (_db.update(_db.goals)..where((t) => t.id.equals(g.id)))
              .write(GoalsCompanion(achievedAt: Value(achieved)));
        }
      }
    });
    return events;
  }

  Future<List<WorkoutDetail>> _loadHistory() async {
    final rows = await (_db.select(_db.workouts).join([
      innerJoin(_db.workoutExercises,
          _db.workoutExercises.workoutId.equalsExp(_db.workouts.id)),
      innerJoin(_db.exercises,
          _db.exercises.id.equalsExp(_db.workoutExercises.exerciseId)),
      innerJoin(_db.workoutSets,
          _db.workoutSets.workoutExerciseId.equalsExp(_db.workoutExercises.id)),
    ])
          ..where(_db.workouts.status.equalsValue(WorkoutStatus.completed)))
        .get();
    final workouts = <int, Workout>{};
    final entries = <int, (int, WorkoutExercise, Exercise)>{};
    final sets = <int, List<WorkoutSet>>{};
    for (final r in rows) {
      final w = r.readTable(_db.workouts);
      final we = r.readTable(_db.workoutExercises);
      workouts[w.id] = w;
      entries[we.id] = (w.id, we, r.readTable(_db.exercises));
      (sets[we.id] ??= []).add(r.readTable(_db.workoutSets));
    }
    final byWorkout = <int, List<WorkoutExerciseDetail>>{};
    for (final e in entries.entries) {
      final (wid, we, ex) = e.value;
      (byWorkout[wid] ??= [])
          .add(WorkoutExerciseDetail(entry: we, exercise: ex, sets: sets[e.key]!));
    }
    return [
      for (final w in workouts.values)
        WorkoutDetail(workout: w, exercises: byWorkout[w.id] ?? const []),
    ];
  }

  Future<int> addGoal({
    required int exerciseId,
    required GoalType type,
    required double target,
    DateTime? deadline,
  }) async {
    final id = await _db.into(_db.goals).insert(GoalsCompanion.insert(
          exerciseId: exerciseId,
          type: type,
          target: target,
          deadline: Value(deadline),
        ));
    await recompute();
    return id;
  }

  Future<void> deleteGoal(int id) =>
      (_db.delete(_db.goals)..where((g) => g.id.equals(id))).go();
}

RecordType recordTypeForGoal(GoalType t) => switch (t) {
      GoalType.maxWeight => RecordType.maxWeight,
      GoalType.estimatedOneRepMax => RecordType.estimatedOneRepMax,
      GoalType.maxReps => RecordType.maxReps,
    };

/// Date the goal was first reached, or null.
DateTime? goalAchievedAt(Goal g, List<RecordEvent> events) {
  final type = recordTypeForGoal(g.type);
  DateTime? first;
  for (final e in events) {
    if (e.exerciseId != g.exerciseId || e.type != type) continue;
    if (e.value + 0.001 >= g.target) {
      if (first == null || e.achievedAt.isBefore(first)) first = e.achievedAt;
    }
  }
  return first;
}
