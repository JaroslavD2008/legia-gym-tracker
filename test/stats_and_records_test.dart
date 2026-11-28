import 'package:flutter_test/flutter_test.dart';
import 'package:legia_gym_tracker/core/constants/enums.dart';
import 'package:legia_gym_tracker/core/utilities/date_utils.dart';
import 'package:legia_gym_tracker/core/utilities/strength.dart';
import 'package:legia_gym_tracker/core/utilities/units.dart';
import 'package:legia_gym_tracker/features/personal_records/domain/achievements.dart';
import 'package:legia_gym_tracker/features/progress/domain/stats_calculator.dart';

import 'helpers.dart';

void main() {
  test('estimated 1RM and trend comparisons', () {
    expect(estimateOneRepMax(100, 1), 100);
    expect(estimateOneRepMax(100, 10), closeTo(133.33, 0.01));
    expect(estimateOneRepMax(100, 20), 0); // too many reps to estimate
    // Heavier with far fewer reps is not an improvement in strength.
    expect(compareSet(weight: 62.5, reps: 2, prevWeight: 60, prevReps: 10), Trend.decreased);
    expect(compareSet(weight: 60, reps: 11, prevWeight: 60, prevReps: 10), Trend.improved);
    expect(compareSet(weight: 60, reps: 10, prevWeight: 60, prevReps: 10), Trend.maintained);
  });

  test('unit conversion and formatting', () {
    expect(formatNumber(62.50), '62.5');
    expect(unitToKg(kgToUnit(80, WeightUnit.lb), WeightUnit.lb), closeTo(80, 1e-9));
    expect(displayVolume(12400, WeightUnit.kg), '12.4 t');
    expect(parseDecimal('62,5'), 62.5);
  });

  test('personal records follow strength rules and keep history', () async {
    final db = memoryDb();
    final r = Repos(db);
    await r.logWorkout(at: DateTime(2026, 5, 1), sets: {'Bench Press': [(60, 10)]});
    await r.logWorkout(at: DateTime(2026, 5, 3), sets: {'Bench Press': [(65, 2)]});
    await r.logWorkout(at: DateTime(2026, 5, 5), sets: {'Bench Press': [(62.5, 10)]});
    final bench = await r.exercise('Bench Press');
    final records = (await db.select(db.personalRecords).get())
        .where((x) => x.exerciseId == bench.id)
        .toList();
    final strength = records.where((x) => x.type == RecordType.estimatedOneRepMax).toList()
      ..sort((a, b) => a.achievedAt.compareTo(b.achievedAt));
    final heavy = records.where((x) => x.type == RecordType.maxWeight).toList()
      ..sort((a, b) => a.achievedAt.compareTo(b.achievedAt));
    // 65x2 is the heaviest weight but NOT a strength record (e1RM 69.3 < 80).
    expect(heavy.map((x) => x.value), [60, 65]);
    expect(strength.map((x) => x.achievedAt), [DateTime(2026, 5, 1), DateTime(2026, 5, 5)]);
    expect(strength.last.previousValue, closeTo(80, 0.01));

    // Deleting a workout rebuilds the records.
    final last = (await r.workouts.getCompleted()).first;
    await r.workouts.deleteWorkout(last.id);
    final after = (await db.select(db.personalRecords).get())
        .where((x) => x.type == RecordType.estimatedOneRepMax)
        .toList();
    expect(after.length, 1);
    await db.close();
  });

  test('goals are marked achieved from records', () async {
    final db = memoryDb();
    final r = Repos(db);
    final squat = await r.exercise('Back Squat');
    final goalId = await r.records.addGoal(exerciseId: squat.id, type: GoalType.maxWeight, target: 100);
    await r.logWorkout(at: DateTime(2026, 5, 1), sets: {'Back Squat': [(95, 5)]});
    var goal = await (db.select(db.goals)..where((g) => g.id.equals(goalId))).getSingle();
    expect(goal.achievedAt, isNull);
    await r.logWorkout(at: DateTime(2026, 5, 8), sets: {'Back Squat': [(100, 3)]});
    goal = await (db.select(db.goals)..where((g) => g.id.equals(goalId))).getSingle();
    expect(goal.achievedAt, DateTime(2026, 5, 8));
    await db.close();
  });

  test('statistics come from recorded workouts', () async {
    final db = memoryDb();
    final r = Repos(db);
    // Week of Mon 2026-06-01.
    await r.logWorkout(at: DateTime(2026, 6, 1, 18), sets: {
      'Bench Press': [(60, 10), (60, 10)],
      'Lat Pulldown': [(50, 12)],
    });
    await r.logWorkout(at: DateTime(2026, 6, 3, 18), sets: {
      'Back Squat': [(100, 5)],
    });
    await r.logWorkout(at: DateTime(2026, 6, 9, 18), sets: {
      'Bench Press': [(62.5, 8)],
    });
    final all = await r.workouts.getCompleted();
    final week = periodRange(StatsPeriod.week, DateTime(2026, 6, 3));
    final s = overviewStats(all, week, now: DateTime(2026, 6, 7));
    expect(s.workouts, 2);
    expect(s.volume, 60 * 10 * 2 + 50 * 12 + 100 * 5);
    expect(s.sets, 4);
    expect(s.reps, 37);
    expect(s.averageDuration, const Duration(minutes: 60));
    expect(s.workoutsPerWeek, 2);

    final (size, buckets) = volumeBuckets(StatsPeriod.week, week, all);
    expect(size, BucketSize.day);
    expect(buckets.length, 7);
    expect(buckets[0].value, 1800);
    expect(buckets[2].value, 500);

    final muscles = muscleStats(all);
    expect(muscles.first.muscle, MuscleGroup.chest);
    expect(muscles.first.sets, 3);
    expect(muscles.first.workouts, 2);

    final freq = weeklyFrequency(all, DateTime(2026, 6, 10), weeks: 2);
    expect(freq.map((b) => b.count), [2, 1]);

    final bench = await r.exercise('Bench Press');
    final sessions = exerciseSessions(all, bench.id);
    expect(sessions.length, 2);
    expect(sessions.first.maxWeight, 60);
    expect(sessions.last.estimatedOneRepMax, closeTo(62.5 * (1 + 8 / 30), 0.001));

    final month = periodRange(StatsPeriod.month, DateTime(2026, 6, 15));
    expect(month.start, DateTime(2026, 6, 1));
    expect(month.end, DateTime(2026, 7, 1));
    expect(shiftAnchor(StatsPeriod.month, DateTime(2026, 1, 31), -1), DateTime(2025, 12, 1));
    expect(daysBetween(DateTime(2026, 3, 28), DateTime(2026, 3, 31)), 3);

    final ach = computeAchievements(workouts: all, longestStreak: 3, records: const []);
    expect(ach.firstWhere((a) => a.id == 'workouts_1').unlocked, isTrue);
    expect(ach.firstWhere((a) => a.id == 'workouts_10').unlocked, isFalse);
    await db.close();
  });

  test('empty history gives empty statistics', () {
    final s = overviewStats(const [], periodRange(StatsPeriod.year, DateTime(2026, 1, 1)));
    expect(s.workouts, 0);
    expect(s.volume, 0);
  });
}
