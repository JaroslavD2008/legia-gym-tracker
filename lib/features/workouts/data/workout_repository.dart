import 'package:drift/drift.dart';

import '../../../core/constants/enums.dart';
import '../../../core/database/app_database.dart';
import '../../../shared/models/workout_detail.dart';
import '../../personal_records/data/records_repository.dart';
import '../../personal_records/domain/record_calculator.dart';
import '../../templates/data/template_repository.dart';

/// Values used to prefill a new set.
typedef SetValues = ({double weight, int reps});

/// Builds [count] prefilled sets from the previous performance. Missing
/// previous sets repeat the last previous set; without history the target
/// reps are used with an empty weight.
List<SetValues> buildPrefill(
    List<WorkoutSet>? previous, int count, int? targetReps) {
  final prev = previous ?? const <WorkoutSet>[];
  final n = count < 1 ? 1 : count;
  return [
    for (var i = 0; i < n; i++)
      if (prev.isNotEmpty)
        (
          weight: prev[i < prev.length ? i : prev.length - 1].weight,
          reps: prev[i < prev.length ? i : prev.length - 1].reps,
        )
      else
        (weight: 0.0, reps: targetReps ?? 0),
  ];
}

class FinishResult {
  const FinishResult({required this.workoutId, required this.newRecords});
  final int workoutId;

  /// Records set in this workout that beat an earlier value.
  final List<RecordEvent> newRecords;
}

class WorkoutRepository {
  WorkoutRepository(this._db, this._records);
  final AppDatabase _db;
  final RecordsRepository _records;

  // ---------------------------------------------------------------- queries

  JoinedSelectStatement<HasResultSet, dynamic> _detailQuery() {
    return _db.select(_db.workouts).join([
      leftOuterJoin(_db.workoutExercises,
          _db.workoutExercises.workoutId.equalsExp(_db.workouts.id)),
      leftOuterJoin(_db.exercises,
          _db.exercises.id.equalsExp(_db.workoutExercises.exerciseId)),
      leftOuterJoin(_db.workoutSets,
          _db.workoutSets.workoutExerciseId.equalsExp(_db.workoutExercises.id)),
    ])
      ..orderBy([
        OrderingTerm.desc(_db.workouts.startedAt),
        OrderingTerm.desc(_db.workouts.id),
        OrderingTerm.asc(_db.workoutExercises.position),
        OrderingTerm.asc(_db.workoutExercises.id),
        OrderingTerm.asc(_db.workoutSets.position),
        OrderingTerm.asc(_db.workoutSets.id),
      ]);
  }

  List<WorkoutDetail> _group(List<TypedResult> rows) {
    final order = <int>[];
    final workouts = <int, Workout>{};
    final exOrder = <int, List<int>>{};
    final entries = <int, WorkoutExercise>{};
    final exercises = <int, Exercise>{};
    final sets = <int, List<WorkoutSet>>{};
    for (final r in rows) {
      final w = r.readTable(_db.workouts);
      if (!workouts.containsKey(w.id)) {
        workouts[w.id] = w;
        exOrder[w.id] = [];
        order.add(w.id);
      }
      final we = r.readTableOrNull(_db.workoutExercises);
      final ex = r.readTableOrNull(_db.exercises);
      if (we == null || ex == null) continue;
      if (!entries.containsKey(we.id)) {
        entries[we.id] = we;
        exercises[we.id] = ex;
        sets[we.id] = [];
        exOrder[w.id]!.add(we.id);
      }
      final s = r.readTableOrNull(_db.workoutSets);
      if (s != null) sets[we.id]!.add(s);
    }
    return [
      for (final id in order)
        WorkoutDetail(
          workout: workouts[id]!,
          exercises: [
            for (final weId in exOrder[id]!)
              WorkoutExerciseDetail(
                  entry: entries[weId]!,
                  exercise: exercises[weId]!,
                  sets: sets[weId]!),
          ],
        ),
    ];
  }

  /// All completed workouts, newest first.
  Stream<List<WorkoutDetail>> watchCompleted() {
    final q = _detailQuery()
      ..where(_db.workouts.status.equalsValue(WorkoutStatus.completed));
    return q.watch().map(_group);
  }

  Future<List<WorkoutDetail>> getCompleted() async {
    final q = _detailQuery()
      ..where(_db.workouts.status.equalsValue(WorkoutStatus.completed));
    return _group(await q.get());
  }

  Stream<WorkoutDetail?> watchWorkout(int id) {
    final q = _detailQuery()..where(_db.workouts.id.equals(id));
    return q.watch().map((rows) {
      final g = _group(rows);
      return g.isEmpty ? null : g.first;
    });
  }

  Future<WorkoutDetail?> getWorkout(int id) async {
    final q = _detailQuery()..where(_db.workouts.id.equals(id));
    final g = _group(await q.get());
    return g.isEmpty ? null : g.first;
  }

  Stream<Workout?> watchActive() => (_db.select(_db.workouts)
        ..where((w) => w.status.equalsValue(WorkoutStatus.active))
        ..orderBy([(w) => OrderingTerm.desc(w.startedAt)])
        ..limit(1))
      .watchSingleOrNull();

  Future<Workout?> getActive() => (_db.select(_db.workouts)
        ..where((w) => w.status.equalsValue(WorkoutStatus.active))
        ..orderBy([(w) => OrderingTerm.desc(w.startedAt)])
        ..limit(1))
      .getSingleOrNull();

  // ---------------------------------------------------------- start / end

  /// Starts a workout from a template, prefilling each exercise with the
  /// values from the last time it was performed.
  Future<int> startFromTemplate(TemplateDetail template, {DateTime? now}) {
    return _db.transaction(() async {
      final history = await getCompleted();
      final start = now ?? DateTime.now();
      final workoutId = await _db.into(_db.workouts).insert(
            WorkoutsCompanion.insert(
              name: template.template.name,
              templateId: Value(template.id),
              startedAt: start,
              status: WorkoutStatus.active,
            ),
          );
      for (var i = 0; i < template.exercises.length; i++) {
        final te = template.exercises[i];
        final prev = findPreviousPerformance(history, te.exercise.id);
        await _insertExercise(
          workoutId: workoutId,
          exerciseId: te.exercise.id,
          position: i,
          values: buildPrefill(prev?.sets, te.entry.sets, te.entry.targetReps),
          targetReps: te.entry.targetReps,
          restSeconds: te.entry.restSeconds,
          notes: te.entry.notes,
        );
      }
      return workoutId;
    });
  }

  Future<int> startEmpty(String name, {DateTime? now}) {
    return _db.into(_db.workouts).insert(WorkoutsCompanion.insert(
          name: name,
          startedAt: now ?? DateTime.now(),
          status: WorkoutStatus.active,
        ));
  }

  /// Starts a new active workout that repeats an old one (same exercises
  /// and values, nothing marked complete).
  Future<int> startFromWorkout(int sourceWorkoutId) {
    return _db.transaction(() async {
      final src = await getWorkout(sourceWorkoutId);
      if (src == null) throw StateError('Workout not found');
      final workoutId = await _db.into(_db.workouts).insert(
            WorkoutsCompanion.insert(
              name: src.workout.name,
              templateId: Value(src.workout.templateId),
              startedAt: DateTime.now(),
              status: WorkoutStatus.active,
            ),
          );
      var pos = 0;
      for (final e in src.exercises) {
        final values = e.completedSets.isNotEmpty
            ? [for (final s in e.completedSets) (weight: s.weight, reps: s.reps)]
            : buildPrefill(null, 3, e.entry.targetReps);
        await _insertExercise(
          workoutId: workoutId,
          exerciseId: e.exercise.id,
          position: pos++,
          values: values,
          targetReps: e.entry.targetReps,
          restSeconds: e.entry.restSeconds,
          notes: e.entry.notes,
        );
      }
      return workoutId;
    });
  }

  Future<int> _insertExercise({
    required int workoutId,
    required int exerciseId,
    required int position,
    required List<SetValues> values,
    int? targetReps,
    int? restSeconds,
    String? notes,
  }) async {
    final weId = await _db.into(_db.workoutExercises).insert(
          WorkoutExercisesCompanion.insert(
            workoutId: workoutId,
            exerciseId: exerciseId,
            position: position,
            targetReps: Value(targetReps),
            restSeconds: Value(restSeconds),
            notes: Value(notes),
          ),
        );
    await _db.batch((b) {
      b.insertAll(_db.workoutSets, [
        for (var i = 0; i < values.length; i++)
          WorkoutSetsCompanion.insert(
            workoutExerciseId: weId,
            position: i,
            weight: Value(values[i].weight),
            reps: Value(values[i].reps),
          ),
      ]);
    });
    return weId;
  }

  /// Finishes a workout. Unchecked sets are either counted
  /// ([includeUnchecked]) or dropped; exercises without completed sets are
  /// kept as skipped so the history shows what was planned.
  Future<FinishResult> finish(int workoutId,
      {bool includeUnchecked = false, DateTime? endedAt}) async {
    await _db.transaction(() async {
      final detail = await getWorkout(workoutId);
      if (detail == null) throw StateError('Workout not found');
      for (final e in detail.exercises) {
        for (final s in e.sets) {
          final hasValues = s.reps > 0;
          if (!s.completed && includeUnchecked && hasValues) {
            await (_db.update(_db.workoutSets)..where((t) => t.id.equals(s.id)))
                .write(const WorkoutSetsCompanion(completed: Value(true)));
          } else if (!s.completed || !hasValues) {
            await (_db.delete(_db.workoutSets)..where((t) => t.id.equals(s.id)))
                .go();
          }
        }
        final remaining = await (_db.select(_db.workoutSets)
              ..where((t) => t.workoutExerciseId.equals(e.entry.id)))
            .get();
        if (remaining.isEmpty && !e.entry.skipped) {
          await (_db.update(_db.workoutExercises)
                ..where((t) => t.id.equals(e.entry.id)))
              .write(const WorkoutExercisesCompanion(skipped: Value(true)));
        }
        await _renumberSets(e.entry.id);
      }
      await (_db.update(_db.workouts)..where((w) => w.id.equals(workoutId)))
          .write(WorkoutsCompanion(
        status: const Value(WorkoutStatus.completed),
        endedAt: Value(endedAt ?? DateTime.now()),
      ));
    });
    final events = await _records.recompute();
    final newRecords = events
        .where((e) => e.workoutId == workoutId && e.previousValue != null)
        .toList();
    return FinishResult(workoutId: workoutId, newRecords: newRecords);
  }

  /// Discards an active workout entirely.
  Future<void> cancel(int workoutId) =>
      (_db.delete(_db.workouts)..where((w) => w.id.equals(workoutId))).go();

  Future<void> deleteWorkout(int workoutId) async {
    await (_db.delete(_db.workouts)..where((w) => w.id.equals(workoutId))).go();
    await _records.recompute();
  }

  /// Call after editing a completed workout.
  Future<void> commitHistoryEdit() => _records.recompute();

  // ------------------------------------------------------------- editing

  Future<void> rename(int workoutId, String name) =>
      (_db.update(_db.workouts)..where((w) => w.id.equals(workoutId)))
          .write(WorkoutsCompanion(name: Value(name.trim())));

  Future<void> updateNotes(int workoutId, String? notes) =>
      (_db.update(_db.workouts)..where((w) => w.id.equals(workoutId))).write(
          WorkoutsCompanion(
              notes: Value((notes?.trim().isEmpty ?? true) ? null : notes!.trim())));

  Future<void> updateTimes(int workoutId, DateTime startedAt, DateTime? endedAt) =>
      (_db.update(_db.workouts)..where((w) => w.id.equals(workoutId))).write(
          WorkoutsCompanion(startedAt: Value(startedAt), endedAt: Value(endedAt)));

  /// Adds an exercise to a workout, prefilled from its last performance.
  Future<int> addExercise(int workoutId, int exerciseId) {
    return _db.transaction(() async {
      final workout = await (_db.select(_db.workouts)
            ..where((w) => w.id.equals(workoutId)))
          .getSingle();
      final history = await getCompleted();
      final prev = findPreviousPerformance(history, exerciseId,
          before: workout.startedAt, excludeWorkoutId: workoutId);
      final maxPos = await _maxExercisePosition(workoutId);
      return _insertExercise(
        workoutId: workoutId,
        exerciseId: exerciseId,
        position: maxPos + 1,
        values: buildPrefill(prev?.sets, prev?.sets.length ?? 3, 10),
        targetReps: null,
      );
    });
  }

  Future<int> _maxExercisePosition(int workoutId) async {
    final maxExp = _db.workoutExercises.position.max();
    final row = await (_db.selectOnly(_db.workoutExercises)
          ..addColumns([maxExp])
          ..where(_db.workoutExercises.workoutId.equals(workoutId)))
        .getSingle();
    return row.read(maxExp) ?? -1;
  }

  Future<void> removeExercise(int workoutExerciseId) =>
      (_db.delete(_db.workoutExercises)
            ..where((t) => t.id.equals(workoutExerciseId)))
          .go();

  Future<void> setSkipped(int workoutExerciseId, bool skipped) =>
      (_db.update(_db.workoutExercises)
            ..where((t) => t.id.equals(workoutExerciseId)))
          .write(WorkoutExercisesCompanion(skipped: Value(skipped)));

  Future<void> updateExerciseNotes(int workoutExerciseId, String? notes) =>
      (_db.update(_db.workoutExercises)
            ..where((t) => t.id.equals(workoutExerciseId)))
          .write(WorkoutExercisesCompanion(
              notes: Value((notes?.trim().isEmpty ?? true) ? null : notes!.trim())));

  Future<void> updateExerciseRest(int workoutExerciseId, int? seconds) =>
      (_db.update(_db.workoutExercises)
            ..where((t) => t.id.equals(workoutExerciseId)))
          .write(WorkoutExercisesCompanion(restSeconds: Value(seconds)));

  /// Moves an exercise one place up (-1) or down (+1).
  Future<void> moveExercise(int workoutId, int workoutExerciseId, int delta) {
    return _db.transaction(() async {
      final list = await (_db.select(_db.workoutExercises)
            ..where((t) => t.workoutId.equals(workoutId))
            ..orderBy([(t) => OrderingTerm.asc(t.position), (t) => OrderingTerm.asc(t.id)]))
          .get();
      final idx = list.indexWhere((e) => e.id == workoutExerciseId);
      final target = idx + delta;
      if (idx < 0 || target < 0 || target >= list.length) return;
      final item = list.removeAt(idx);
      list.insert(target, item);
      for (var i = 0; i < list.length; i++) {
        await (_db.update(_db.workoutExercises)
              ..where((t) => t.id.equals(list[i].id)))
            .write(WorkoutExercisesCompanion(position: Value(i)));
      }
    });
  }

  /// Adds a set. By default copies the values of the last set.
  Future<int> addSet(int workoutExerciseId, {SetValues? values}) {
    return _db.transaction(() async {
      final existing = await (_db.select(_db.workoutSets)
            ..where((t) => t.workoutExerciseId.equals(workoutExerciseId))
            ..orderBy([(t) => OrderingTerm.asc(t.position)]))
          .get();
      final last = existing.isEmpty ? null : existing.last;
      final v = values ?? (weight: last?.weight ?? 0.0, reps: last?.reps ?? 0);
      return _db.into(_db.workoutSets).insert(WorkoutSetsCompanion.insert(
            workoutExerciseId: workoutExerciseId,
            position: existing.isEmpty ? 0 : existing.last.position + 1,
            weight: Value(v.weight),
            reps: Value(v.reps),
          ));
    });
  }

  Future<void> deleteSet(WorkoutSet set) {
    return _db.transaction(() async {
      await (_db.delete(_db.workoutSets)..where((t) => t.id.equals(set.id))).go();
      await _renumberSets(set.workoutExerciseId);
    });
  }

  Future<void> _renumberSets(int workoutExerciseId) async {
    final rows = await (_db.select(_db.workoutSets)
          ..where((t) => t.workoutExerciseId.equals(workoutExerciseId))
          ..orderBy([(t) => OrderingTerm.asc(t.position), (t) => OrderingTerm.asc(t.id)]))
        .get();
    for (var i = 0; i < rows.length; i++) {
      if (rows[i].position != i) {
        await (_db.update(_db.workoutSets)..where((t) => t.id.equals(rows[i].id)))
            .write(WorkoutSetsCompanion(position: Value(i)));
      }
    }
  }

  Future<void> updateSet(int setId, {double? weight, int? reps}) =>
      (_db.update(_db.workoutSets)..where((t) => t.id.equals(setId))).write(
          WorkoutSetsCompanion(
        weight: weight == null ? const Value.absent() : Value(weight),
        reps: reps == null ? const Value.absent() : Value(reps),
      ));

  Future<void> setCompleted(int setId, bool completed) =>
      (_db.update(_db.workoutSets)..where((t) => t.id.equals(setId)))
          .write(WorkoutSetsCompanion(completed: Value(completed)));
}
