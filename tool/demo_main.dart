// Demo entry point used ONLY to take README screenshots.
// It runs the real app on a throw-away in-memory database filled with
// sample workouts. It is not part of the production app (lib/main.dart).
//
//   flutter run -t tool/demo_main.dart
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:legia_gym_tracker/app/app.dart';
import 'package:legia_gym_tracker/core/database/app_database.dart';
import 'package:legia_gym_tracker/core/constants/enums.dart';
import 'package:legia_gym_tracker/core/providers.dart';
import 'package:legia_gym_tracker/core/utilities/date_utils.dart';
import 'package:legia_gym_tracker/features/membership/data/membership_repository.dart';
import 'package:legia_gym_tracker/features/personal_records/data/records_repository.dart';
import 'package:legia_gym_tracker/features/schedule/data/schedule_repository.dart';
import 'package:legia_gym_tracker/features/templates/data/template_repository.dart';
import 'package:legia_gym_tracker/features/workouts/data/workout_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Intl.defaultLocale = 'en';
  final db = AppDatabase(NativeDatabase.memory());
  await _seedDemo(db);
  runApp(ProviderScope(
    overrides: [databaseProvider.overrideWithValue(db)],
    child: const LegiaGymApp(),
  ));
}

Future<void> _seedDemo(AppDatabase db) async {
  final records = RecordsRepository(db);
  final templates = TemplateRepository(db);
  final workouts = WorkoutRepository(db, records);
  await templates.createStarterTemplates();
  final all = await templates.watchAll().first;
  TemplateDetail t(String name) => all.firstWhere((x) => x.template.name == name);
  final push = t('Push Day'), pull = t('Pull Day'), legs = t('Leg Day');

  final start = addDays(startOfWeek(today()), -7 * 9);
  await ScheduleRepository(db).saveWeek([
    ScheduleDayInput(weekday: 1, isTraining: true, templateId: push.id),
    const ScheduleDayInput(weekday: 2, isTraining: false),
    ScheduleDayInput(weekday: 3, isTraining: true, templateId: pull.id),
    const ScheduleDayInput(weekday: 4, isTraining: false),
    ScheduleDayInput(weekday: 5, isTraining: true, templateId: legs.id),
    const ScheduleDayInput(weekday: 6, isTraining: false),
    const ScheduleDayInput(weekday: 7, isTraining: false),
  ], from: start);

  // Base working weights per exercise (kg) that slowly progress.
  const base = {
    'Bench Press': 60.0, 'Incline Dumbbell Press': 22.0, 'Shoulder Press Machine': 40.0,
    'Lateral Raise': 8.0, 'Triceps Pushdown': 25.0, 'Lat Pulldown': 50.0,
    'Seated Cable Row': 50.0, 'One-Arm Dumbbell Row': 24.0, 'Face Pull': 20.0,
    'Dumbbell Curl': 12.0, 'Back Squat': 80.0, 'Leg Press': 140.0,
    'Romanian Deadlift': 70.0, 'Lying Leg Curl': 35.0, 'Standing Calf Raise': 60.0,
  };

  var week = 0;
  for (var d = start; d.isBefore(today()); d = addDays(d, 1)) {
    final template = switch (d.weekday) { 1 => push, 3 => pull, 5 => legs, _ => null };
    if (template == null) continue;
    week = daysBetween(start, d) ~/ 7;
    if (week == 3 && d.weekday == 3) continue; // one missed day for realism
    final at = DateTime(d.year, d.month, d.day, 17, 30);
    final id = await workouts.startFromTemplate(template, now: at);
    final w = (await workouts.getWorkout(id))!;
    for (final e in w.exercises) {
      final b = base[e.exercise.name] ?? 20;
      final step = b >= 50 ? 2.5 : 1.0;
      final weight = b + step * (week ~/ 2);
      for (var i = 0; i < e.sets.length; i++) {
        final reps = (e.entry.targetReps ?? 10) - (i == e.sets.length - 1 ? 1 : 0) + (week % 2);
        await workouts.updateSet(e.sets[i].id, weight: weight, reps: reps);
        await workouts.setCompleted(e.sets[i].id, true);
      }
    }
    await workouts.finish(id, endedAt: at.add(Duration(minutes: 55 + (week * 3) % 20)));
  }

  // A workout in progress for the tracking screen.
  final active = await workouts.startFromTemplate(push, now: DateTime.now().subtract(const Duration(minutes: 23)));
  final w = (await workouts.getWorkout(active))!;
  final bench = w.exercises.first;
  await workouts.updateSet(bench.sets[0].id, weight: bench.sets[0].weight + 2.5, reps: bench.sets[0].reps);
  await workouts.setCompleted(bench.sets[0].id, true);
  await workouts.setCompleted(bench.sets[1].id, true);

  final m = MembershipRepository(db);
  await m.add(start: addDays(today(), -75), expiration: addDays(today(), -46));
  await m.add(start: addDays(today(), -45), expiration: addDays(today(), 12));

  final squat = all.expand((x) => x.exercises).firstWhere((e) => e.exercise.name == 'Back Squat');
  final benchEx = all.expand((x) => x.exercises).firstWhere((e) => e.exercise.name == 'Bench Press');
  await records.addGoal(exerciseId: benchEx.exercise.id, type: GoalType.maxWeight, target: 80);
  await records.addGoal(exerciseId: squat.exercise.id, type: GoalType.estimatedOneRepMax, target: 120);
}
