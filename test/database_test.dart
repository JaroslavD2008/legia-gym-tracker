import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:legia_gym_tracker/core/constants/enums.dart';
import 'package:legia_gym_tracker/core/database/app_database.dart';
import 'package:legia_gym_tracker/core/database/seed_exercises.dart';
import 'package:legia_gym_tracker/features/exercises/data/exercise_repository.dart';
import 'package:legia_gym_tracker/features/settings/data/backup_service.dart';
import 'package:legia_gym_tracker/features/settings/data/settings_repository.dart';
import 'package:legia_gym_tracker/features/templates/data/template_repository.dart';

import 'helpers.dart';

void main() {
  test('new database is seeded with the exercise library', () async {
    final db = memoryDb();
    final all = await db.select(db.exercises).get();
    expect(all.length, seedExercises.length);
    expect(all.every((e) => !e.isCustom), isTrue);
    // No fake user data.
    expect(await db.select(db.workouts).get(), isEmpty);
    expect(await db.select(db.workoutTemplates).get(), isEmpty);
    await db.close();
  });

  test('data persists after closing and reopening the database file', () async {
    final dir = await Directory.systemTemp.createTemp('legia_db_test');
    final file = File('${dir.path}/test.sqlite');
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

    var db = AppDatabase(NativeDatabase(file));
    final repos = Repos(db);
    final bench = await repos.exercise('Bench Press');
    final templateId = await repos.templates.save(
      name: 'Push Day',
      exercises: [TemplateExerciseDraft(exercise: bench, sets: 3, targetReps: 8)],
    );
    await repos.logWorkout(at: DateTime(2026, 1, 5, 18), sets: {
      'Bench Press': [(60, 10), (60, 8)],
    });
    await SettingsRepository(db).save(const AppSettings(weightUnit: WeightUnit.lb));
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    final again = Repos(db);
    final template = await again.templates.getById(templateId);
    expect(template!.template.name, 'Push Day');
    expect(template.exercises.single.exercise.name, 'Bench Press');
    final history = await again.workouts.getCompleted();
    expect(history.single.completedSetCount, 2);
    expect((await SettingsRepository(db).load()).weightUnit, WeightUnit.lb);
    // Seeding only happens once.
    expect((await db.select(db.exercises).get()).length, seedExercises.length);
    await db.close();
    await dir.delete(recursive: true);
  });

  test('custom exercise in history is archived instead of deleted', () async {
    final db = memoryDb();
    final repos = Repos(db);
    final exercises = ExerciseRepository(db);
    final id = await exercises.create(
        name: 'Legia Hammer Press', primary: MuscleGroup.chest, equipment: Equipment.machine);
    expect(await exercises.nameExists('legia hammer press'), isTrue);
    await repos.logWorkout(at: DateTime(2026, 2, 1), sets: {
      'Legia Hammer Press': [(40, 12)],
    });
    final archived = await exercises.delete(id);
    expect(archived, isTrue);
    final history = await repos.workouts.getCompleted();
    expect(history.single.exercises.single.exercise.name, 'Legia Hammer Press');

    final unused = await exercises.create(
        name: 'Unused', primary: MuscleGroup.abs, equipment: Equipment.other);
    expect(await exercises.delete(unused), isFalse);
    expect(await exercises.getById(unused), isNull);
    await db.close();
  });

  test('backup round trip restores all data', () async {
    final db = memoryDb();
    final repos = Repos(db);
    await repos.logWorkout(at: DateTime(2026, 3, 1), sets: {
      'Back Squat': [(100, 5), (100, 5)],
    });
    final backup = BackupService(db);
    final data = await backup.buildBackup();
    expect(backup.validate(data), 1);

    final other = memoryDb();
    await BackupService(other).restore(data);
    final restored = await Repos(other).workouts.getCompleted();
    expect(restored.single.volume, 1000);
    expect(() => backup.validate({'app': 'something else'}), throwsA(isA<BackupFormatException>()));
    await db.close();
    await other.close();
  });
}
