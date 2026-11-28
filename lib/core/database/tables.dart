import 'package:drift/drift.dart';

import '../constants/enums.dart';

/// Exercise library. Built-in exercises are seeded on first launch; custom
/// exercises have [isCustom] = true. Exercises that appear in workout history
/// are archived instead of deleted so history stays intact.
@DataClassName('Exercise')
@TableIndex(name: 'idx_exercises_muscle', columns: {#primaryMuscle})
class Exercises extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 80)();
  TextColumn get primaryMuscle => textEnum<MuscleGroup>()();

  /// Comma separated [MuscleGroup] names.
  TextColumn get secondaryMuscles => text().withDefault(const Constant(''))();
  TextColumn get equipment => textEnum<Equipment>()();
  TextColumn get description => text().nullable()();
  BoolColumn get isCustom => boolean().withDefault(const Constant(false))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('WorkoutTemplate')
class WorkoutTemplates extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 60)();
  TextColumn get notes => text().nullable()();
  IntColumn get colorIndex => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('TemplateExercise')
@TableIndex(name: 'idx_template_exercises_template', columns: {#templateId})
class TemplateExercises extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get templateId =>
      integer().references(WorkoutTemplates, #id, onDelete: KeyAction.cascade)();
  IntColumn get exerciseId =>
      integer().references(Exercises, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  IntColumn get sets => integer().withDefault(const Constant(3))();
  IntColumn get targetReps => integer().withDefault(const Constant(10))();
  IntColumn get restSeconds => integer().nullable()();
  TextColumn get notes => text().nullable()();
}

/// A workout session. [templateId] is set to NULL when a template is deleted,
/// the snapshot [name] keeps history readable.
@DataClassName('Workout')
@TableIndex(name: 'idx_workouts_started', columns: {#startedAt})
@TableIndex(name: 'idx_workouts_status', columns: {#status})
@TableIndex(name: 'idx_workouts_template', columns: {#templateId})
class Workouts extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get templateId => integer()
      .nullable()
      .references(WorkoutTemplates, #id, onDelete: KeyAction.setNull)();
  TextColumn get name => text().withLength(min: 1, max: 60)();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get endedAt => dateTime().nullable()();
  TextColumn get status => textEnum<WorkoutStatus>()();
  TextColumn get notes => text().nullable()();
}

@DataClassName('WorkoutExercise')
@TableIndex(name: 'idx_workout_exercises_workout', columns: {#workoutId})
@TableIndex(name: 'idx_workout_exercises_exercise', columns: {#exerciseId})
class WorkoutExercises extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get workoutId =>
      integer().references(Workouts, #id, onDelete: KeyAction.cascade)();
  IntColumn get exerciseId => integer().references(Exercises, #id)();
  IntColumn get position => integer()();
  IntColumn get targetReps => integer().nullable()();
  IntColumn get restSeconds => integer().nullable()();
  TextColumn get notes => text().nullable()();
  BoolColumn get skipped => boolean().withDefault(const Constant(false))();
}

/// Weights are always stored in kilograms.
@DataClassName('WorkoutSet')
@TableIndex(name: 'idx_workout_sets_exercise', columns: {#workoutExerciseId})
class WorkoutSets extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get workoutExerciseId =>
      integer().references(WorkoutExercises, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  RealColumn get weight => real().withDefault(const Constant(0))();
  IntColumn get reps => integer().withDefault(const Constant(0))();
  BoolColumn get completed => boolean().withDefault(const Constant(false))();
}

/// Weekly schedule. Every edit inserts a new version effective from a date, so
/// changing the plan never rewrites how past days are judged for the streak.
@DataClassName('ScheduleEntry')
@TableIndex(name: 'idx_schedule_effective', columns: {#effectiveFrom})
class ScheduleEntries extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// 1 = Monday … 7 = Sunday ([DateTime.weekday]).
  IntColumn get weekday => integer()();
  BoolColumn get isTraining => boolean()();
  IntColumn get templateId => integer()
      .nullable()
      .references(WorkoutTemplates, #id, onDelete: KeyAction.setNull)();

  /// Local midnight of the first day this version applies to.
  DateTimeColumn get effectiveFrom => dateTime()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {weekday, effectiveFrom},
      ];
}

/// Record-breaking events derived from workout history. Rebuilt in a
/// transaction whenever workout history changes so it can never drift from it.
@DataClassName('PersonalRecord')
@TableIndex(name: 'idx_records_exercise', columns: {#exerciseId})
class PersonalRecords extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get exerciseId =>
      integer().references(Exercises, #id, onDelete: KeyAction.cascade)();
  TextColumn get type => textEnum<RecordType>()();
  RealColumn get value => real()();
  RealColumn get previousValue => real().nullable()();
  RealColumn get weight => real()();
  IntColumn get reps => integer()();
  IntColumn get workoutId =>
      integer().references(Workouts, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get achievedAt => dateTime()();
}

@DataClassName('Goal')
class Goals extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get exerciseId =>
      integer().references(Exercises, #id, onDelete: KeyAction.cascade)();
  TextColumn get type => textEnum<GoalType>()();
  RealColumn get target => real()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deadline => dateTime().nullable()();
  DateTimeColumn get achievedAt => dateTime().nullable()();
}

/// Membership periods. The row with the latest [expirationDate] (ties broken
/// by id) is the current membership; older rows form the history.
@DataClassName('Membership')
class Memberships extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get expirationDate => dateTime()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('SettingRow')
class SettingsEntries extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}
