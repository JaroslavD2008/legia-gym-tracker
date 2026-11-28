import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../constants/enums.dart';
import 'seed_exercises.dart';
import 'tables.dart';

export 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [
  Exercises,
  WorkoutTemplates,
  TemplateExercises,
  Workouts,
  WorkoutExercises,
  WorkoutSets,
  ScheduleEntries,
  PersonalRecords,
  Goals,
  Memberships,
  SettingsEntries,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Opens the on-device database file.
  factory AppDatabase.open() =>
      AppDatabase(driftDatabase(name: 'legia_gym_tracker'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await seedLibrary();
        },
        onUpgrade: (m, from, to) async {
          // Add one block per schema version, e.g.
          // if (from < 2) { await m.addColumn(workouts, workouts.bodyWeight); }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  /// Inserts the built-in exercise library.
  Future<void> seedLibrary() async {
    await batch((b) {
      b.insertAll(
        exercises,
        [
          for (final e in seedExercises)
            ExercisesCompanion.insert(
              name: e.name,
              primaryMuscle: e.primary,
              equipment: e.equipment,
              secondaryMuscles: Value(e.secondary.map((m) => m.name).join(',')),
            ),
        ],
      );
    });
  }

  /// Every table, in an order that is safe for inserting (parents first).
  List<TableInfo<Table, dynamic>> get orderedTables => [
        exercises,
        workoutTemplates,
        templateExercises,
        workouts,
        workoutExercises,
        workoutSets,
        scheduleEntries,
        personalRecords,
        goals,
        memberships,
        settingsEntries,
      ];
}

/// Helpers for the comma separated secondary muscle column.
extension ExerciseX on Exercise {
  List<MuscleGroup> get secondaryMuscleList => secondaryMuscles
      .split(',')
      .where((s) => s.isNotEmpty)
      .map((s) => enumByName(MuscleGroup.values, s, MuscleGroup.chest))
      .toList();
}
