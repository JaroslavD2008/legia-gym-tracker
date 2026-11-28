import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:legia_gym_tracker/core/database/app_database.dart';
import 'package:legia_gym_tracker/features/personal_records/data/records_repository.dart';
import 'package:legia_gym_tracker/features/templates/data/template_repository.dart';
import 'package:legia_gym_tracker/features/workouts/data/workout_repository.dart';

AppDatabase memoryDb() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(
      DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
}

class Repos {
  Repos(this.db)
      : records = RecordsRepository(db),
        templates = TemplateRepository(db) {
    workouts = WorkoutRepository(db, records);
  }
  final AppDatabase db;
  final RecordsRepository records;
  final TemplateRepository templates;
  late final WorkoutRepository workouts;

  Future<Exercise> exercise(String name) =>
      (db.select(db.exercises)..where((e) => e.name.equals(name))).getSingle();

  /// Logs a completed workout with the given sets per exercise.
  Future<int> logWorkout({
    required DateTime at,
    required Map<String, List<(double, int)>> sets,
    TemplateDetail? template,
    String name = 'Workout',
  }) async {
    final id = template != null
        ? await workouts.startFromTemplate(template, now: at)
        : await workouts.startEmpty(name, now: at);
    final detail = await workouts.getWorkout(id);
    for (final entry in sets.entries) {
      final ex = await exercise(entry.key);
      var we = detail!.exerciseById(ex.id)?.entry.id;
      we ??= await workouts.addExercise(id, ex.id);
      final current = (await workouts.getWorkout(id))!.exercises.firstWhere((e) => e.entry.id == we);
      for (final s in current.sets) {
        await workouts.deleteSet(s);
      }
      for (final (w, r) in entry.value) {
        final setId = await workouts.addSet(we, values: (weight: w, reps: r));
        await workouts.setCompleted(setId, true);
      }
    }
    await workouts.finish(id, endedAt: at.add(const Duration(minutes: 60)));
    return id;
  }
}
