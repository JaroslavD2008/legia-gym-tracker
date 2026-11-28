import 'package:flutter_test/flutter_test.dart';
import 'package:legia_gym_tracker/core/constants/enums.dart';
import 'package:legia_gym_tracker/core/database/app_database.dart';
import 'package:legia_gym_tracker/features/templates/data/template_repository.dart';
import 'package:legia_gym_tracker/features/workouts/data/workout_repository.dart';
import 'package:legia_gym_tracker/shared/models/workout_detail.dart';

import 'helpers.dart';

void main() {
  late AppDatabase db;
  late Repos repos;
  late TemplateDetail push;

  setUp(() async {
    db = memoryDb();
    repos = Repos(db);
    final bench = await repos.exercise('Bench Press');
    final pushdown = await repos.exercise('Triceps Pushdown');
    final id = await repos.templates.save(name: 'Push Day', exercises: [
      TemplateExerciseDraft(exercise: bench, sets: 3, targetReps: 8),
      TemplateExerciseDraft(exercise: pushdown, sets: 2, targetReps: 12, restSeconds: 60),
    ]);
    push = (await repos.templates.getById(id))!;
  });

  tearDown(() => db.close());

  test('starting from a template creates all exercises in order', () async {
    final id = await repos.workouts.startFromTemplate(push);
    final w = (await repos.workouts.getWorkout(id))!;
    expect(w.workout.status, WorkoutStatus.active);
    expect(w.exercises.map((e) => e.exercise.name), ['Bench Press', 'Triceps Pushdown']);
    expect(w.exercises[0].sets.length, 3);
    expect(w.exercises[1].sets.length, 2);
    // No history: target reps prefilled, weight empty, nothing completed.
    expect(w.exercises[0].sets.every((s) => s.reps == 8 && s.weight == 0 && !s.completed), isTrue);
    expect(w.exercises[1].entry.restSeconds, 60);
  });

  test('next workout is prefilled with previous performance', () async {
    await repos.logWorkout(at: DateTime(2026, 4, 1, 18), template: push, sets: {
      'Bench Press': [(60, 10), (60, 8), (55, 8)],
    });
    final id = await repos.workouts.startFromTemplate(push);
    final w = (await repos.workouts.getWorkout(id))!;
    final bench = w.exercises.first;
    expect(bench.sets.map((s) => (s.weight, s.reps)), [(60.0, 10), (60.0, 8), (55.0, 8)]);
    expect(bench.sets.every((s) => !s.completed), isTrue);
  });

  test('previous performance is found regardless of template', () async {
    // Bench done in an empty (non-template) workout first.
    await repos.logWorkout(at: DateTime(2026, 4, 1), sets: {
      'Bench Press': [(50, 10)],
    });
    await repos.logWorkout(at: DateTime(2026, 4, 5), template: push, sets: {
      'Bench Press': [(62.5, 6)],
    });
    final history = await repos.workouts.getCompleted();
    final bench = await repos.exercise('Bench Press');
    final prev = findPreviousPerformance(history, bench.id);
    expect(prev!.date, DateTime(2026, 4, 5));
    expect(prev.sets.single.weight, 62.5);

    final before = findPreviousPerformance(history, bench.id, before: DateTime(2026, 4, 5));
    expect(before!.sets.single.weight, 50);
  });

  test('finishing drops unchecked sets unless they are counted', () async {
    final id = await repos.workouts.startFromTemplate(push);
    var w = (await repos.workouts.getWorkout(id))!;
    final sets = w.exercises.first.sets;
    await repos.workouts.updateSet(sets[0].id, weight: 70, reps: 5);
    await repos.workouts.setCompleted(sets[0].id, true);
    await repos.workouts.updateSet(sets[1].id, weight: 70, reps: 5);
    await repos.workouts.finish(id);
    w = (await repos.workouts.getWorkout(id))!;
    expect(w.workout.status, WorkoutStatus.completed);
    expect(w.workout.endedAt, isNotNull);
    expect(w.exercises.first.sets.length, 1);
    // Pushdown had nothing completed -> kept as skipped.
    expect(w.exercises[1].entry.skipped, isTrue);

    final id2 = await repos.workouts.startFromTemplate(push);
    final w2 = (await repos.workouts.getWorkout(id2))!;
    await repos.workouts.updateSet(w2.exercises.first.sets[0].id, weight: 72.5, reps: 5);
    await repos.workouts.finish(id2, includeUnchecked: true);
    final done = (await repos.workouts.getWorkout(id2))!;
    // All 3 bench sets had reps, so all count.
    expect(done.exercises.first.completedSets.length, 3);
  });

  test('cancelling removes the active workout', () async {
    final id = await repos.workouts.startFromTemplate(push);
    expect((await repos.workouts.getActive())!.id, id);
    await repos.workouts.cancel(id);
    expect(await repos.workouts.getActive(), isNull);
    expect(await repos.workouts.getWorkout(id), isNull);
  });

  test('deleting a template keeps workout history', () async {
    await repos.logWorkout(at: DateTime(2026, 4, 1), template: push, sets: {
      'Bench Press': [(60, 10)],
    });
    await repos.templates.delete(push.id);
    final history = await repos.workouts.getCompleted();
    expect(history.single.workout.name, 'Push Day');
    expect(history.single.workout.templateId, isNull);
    expect(history.single.completedSetCount, 1);
  });

  test('editing a template does not change past workouts', () async {
    await repos.logWorkout(at: DateTime(2026, 4, 1), template: push, sets: {
      'Bench Press': [(60, 10)],
    });
    final squat = await repos.exercise('Back Squat');
    await repos.templates.save(id: push.id, name: 'Push v2', exercises: [
      TemplateExerciseDraft(exercise: squat),
    ]);
    final history = await repos.workouts.getCompleted();
    expect(history.single.workout.name, 'Push Day');
    expect(history.single.exercises.first.exercise.name, 'Bench Press');
  });

  test('duplicate template and repeat workout', () async {
    final copyId = await repos.templates.duplicate(push.id, 'Push copy');
    final copy = (await repos.templates.getById(copyId))!;
    expect(copy.exercises.length, 2);
    expect(copy.exercises.first.entry.sets, 3);

    final old = await repos.logWorkout(at: DateTime(2026, 4, 1), template: push, sets: {
      'Bench Press': [(60, 10), (65, 6)],
    });
    final newId = await repos.workouts.startFromWorkout(old);
    final w = (await repos.workouts.getWorkout(newId))!;
    expect(w.workout.status, WorkoutStatus.active);
    expect(w.exercises.first.sets.map((s) => s.weight), [60, 65]);
  });

  test('add, copy and delete sets keep positions consistent', () async {
    final id = await repos.workouts.startEmpty('Test');
    final bench = await repos.exercise('Bench Press');
    final we = await repos.workouts.addExercise(id, bench.id);
    var sets = (await repos.workouts.getWorkout(id))!.exercises.single.sets;
    expect(sets.length, 3);
    await repos.workouts.updateSet(sets.last.id, weight: 80, reps: 3);
    await repos.workouts.addSet(we); // copies last set
    sets = (await repos.workouts.getWorkout(id))!.exercises.single.sets;
    expect(sets.length, 4);
    expect((sets.last.weight, sets.last.reps), (80.0, 3));
    await repos.workouts.deleteSet(sets[1]);
    sets = (await repos.workouts.getWorkout(id))!.exercises.single.sets;
    expect(sets.map((s) => s.position), [0, 1, 2]);
  });

  test('buildPrefill repeats the last previous set when more sets are planned', () {
    expect(buildPrefill(null, 2, 10).map((v) => v.reps), [10, 10]);
  });
}
