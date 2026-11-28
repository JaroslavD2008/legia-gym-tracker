import 'package:drift/drift.dart';

import '../../../core/constants/enums.dart';
import '../../../core/database/app_database.dart';

class ExerciseRepository {
  ExerciseRepository(this._db);
  final AppDatabase _db;

  /// Active (non-archived) exercises sorted by name.
  Stream<List<Exercise>> watchActive() => (_db.select(_db.exercises)
        ..where((e) => e.isArchived.equals(false))
        ..orderBy([(e) => OrderingTerm.asc(e.name.collate(Collate.noCase))]))
      .watch();

  Stream<Exercise?> watchById(int id) =>
      (_db.select(_db.exercises)..where((e) => e.id.equals(id)))
          .watchSingleOrNull();

  Future<Exercise?> getById(int id) =>
      (_db.select(_db.exercises)..where((e) => e.id.equals(id)))
          .getSingleOrNull();

  Future<bool> nameExists(String name, {int? exceptId}) async {
    final q = _db.select(_db.exercises)
      ..where((e) =>
          e.name.lower().equals(name.trim().toLowerCase()) &
          e.isArchived.equals(false));
    final rows = await q.get();
    return rows.any((r) => r.id != exceptId);
  }

  Future<int> create({
    required String name,
    required MuscleGroup primary,
    required Equipment equipment,
    List<MuscleGroup> secondary = const [],
    String? description,
  }) {
    return _db.into(_db.exercises).insert(ExercisesCompanion.insert(
          name: name.trim(),
          primaryMuscle: primary,
          equipment: equipment,
          secondaryMuscles: Value(secondary.map((m) => m.name).join(',')),
          description: Value(_blankToNull(description)),
          isCustom: const Value(true),
        ));
  }

  Future<void> update(
    int id, {
    required String name,
    required MuscleGroup primary,
    required Equipment equipment,
    List<MuscleGroup> secondary = const [],
    String? description,
  }) async {
    await (_db.update(_db.exercises)..where((e) => e.id.equals(id))).write(
      ExercisesCompanion(
        name: Value(name.trim()),
        primaryMuscle: Value(primary),
        equipment: Value(equipment),
        secondaryMuscles: Value(secondary.map((m) => m.name).join(',')),
        description: Value(_blankToNull(description)),
      ),
    );
  }

  /// Deletes an exercise. If it appears in workout history it is archived
  /// instead, so past workouts keep their data. Template entries, goals and
  /// records for it are removed either way.
  /// Returns true if the exercise was archived rather than deleted.
  Future<bool> delete(int id) {
    return _db.transaction(() async {
      final used = await (_db.select(_db.workoutExercises)
            ..where((w) => w.exerciseId.equals(id))
            ..limit(1))
          .get();
      if (used.isEmpty) {
        await (_db.delete(_db.exercises)..where((e) => e.id.equals(id))).go();
        return false;
      }
      await (_db.delete(_db.templateExercises)
            ..where((t) => t.exerciseId.equals(id)))
          .go();
      await (_db.delete(_db.goals)..where((g) => g.exerciseId.equals(id))).go();
      await (_db.update(_db.exercises)..where((e) => e.id.equals(id)))
          .write(const ExercisesCompanion(isArchived: Value(true)));
      return true;
    });
  }

  static String? _blankToNull(String? s) =>
      (s == null || s.trim().isEmpty) ? null : s.trim();
}
