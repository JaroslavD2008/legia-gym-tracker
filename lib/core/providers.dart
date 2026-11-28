import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/exercises/data/exercise_repository.dart';
import '../features/membership/data/membership_repository.dart';
import '../features/personal_records/data/records_repository.dart';
import '../features/schedule/data/schedule_repository.dart';
import '../features/schedule/domain/streak_calculator.dart';
import '../features/settings/data/settings_repository.dart';
import '../features/templates/data/template_repository.dart';
import '../features/workouts/data/workout_repository.dart';
import '../shared/models/workout_detail.dart';
import 'database/app_database.dart';
import 'notifications/notification_service.dart';

/// Overridden in `main.dart` (and in tests) with the opened database.
final databaseProvider = Provider<AppDatabase>(
    (ref) => throw UnimplementedError('databaseProvider must be overridden'));

final notificationServiceProvider =
    Provider<NotificationService>((ref) => NoopNotificationService());

// ----------------------------------------------------------- repositories

final exerciseRepositoryProvider =
    Provider((ref) => ExerciseRepository(ref.watch(databaseProvider)));
final templateRepositoryProvider =
    Provider((ref) => TemplateRepository(ref.watch(databaseProvider)));
final recordsRepositoryProvider =
    Provider((ref) => RecordsRepository(ref.watch(databaseProvider)));
final workoutRepositoryProvider = Provider((ref) => WorkoutRepository(
    ref.watch(databaseProvider), ref.watch(recordsRepositoryProvider)));
final scheduleRepositoryProvider =
    Provider((ref) => ScheduleRepository(ref.watch(databaseProvider)));
final membershipRepositoryProvider =
    Provider((ref) => MembershipRepository(ref.watch(databaseProvider)));
final settingsRepositoryProvider =
    Provider((ref) => SettingsRepository(ref.watch(databaseProvider)));

// ----------------------------------------------------------------- streams

final exercisesProvider = StreamProvider<List<Exercise>>(
    (ref) => ref.watch(exerciseRepositoryProvider).watchActive());

final exerciseByIdProvider = StreamProvider.autoDispose.family<Exercise?, int>(
    (ref, id) => ref.watch(exerciseRepositoryProvider).watchById(id));

final templatesProvider =StreamProvider<List<TemplateDetail>>(
    (ref) => ref.watch(templateRepositoryProvider).watchAll());

final completedWorkoutsProvider = StreamProvider<List<WorkoutDetail>>(
    (ref) => ref.watch(workoutRepositoryProvider).watchCompleted());

final activeWorkoutProvider = StreamProvider<Workout?>(
    (ref) => ref.watch(workoutRepositoryProvider).watchActive());

final workoutDetailProvider = StreamProvider.family<WorkoutDetail?, int>(
    (ref, id) => ref.watch(workoutRepositoryProvider).watchWorkout(id));

final scheduleEntriesProvider = StreamProvider<List<ScheduleEntry>>(
    (ref) => ref.watch(scheduleRepositoryProvider).watchAll());

final membershipsProvider = StreamProvider<List<Membership>>(
    (ref) => ref.watch(membershipRepositoryProvider).watchAll());

final recordsProvider = StreamProvider<List<PersonalRecord>>(
    (ref) => ref.watch(recordsRepositoryProvider).watchAll());

final goalsProvider = StreamProvider<List<Goal>>(
    (ref) => ref.watch(recordsRepositoryProvider).watchGoals());

// ----------------------------------------------------------------- derived

final scheduleResolverProvider = Provider<ScheduleResolver>((ref) =>
    ScheduleResolver(ref.watch(scheduleEntriesProvider).value ?? const []));

/// Streak and calendar status, null while data is loading.
final streakProvider = Provider<StreakResult?>((ref) {
  final schedule = ref.watch(scheduleEntriesProvider).value;
  final workouts = ref.watch(completedWorkoutsProvider).value;
  if (schedule == null || workouts == null) return null;
  return calculateStreak(
    schedule: schedule,
    workoutDates: workouts.map((w) => w.date),
    now: DateTime.now(),
  );
});

final membershipStatusProvider = Provider<MembershipStatus?>((ref) {
  final all = ref.watch(membershipsProvider).value;
  if (all == null) return null;
  return membershipStatus(all, DateTime.now());
});
