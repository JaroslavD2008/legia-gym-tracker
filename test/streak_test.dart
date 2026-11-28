import 'package:flutter_test/flutter_test.dart';
import 'package:legia_gym_tracker/core/database/app_database.dart';
import 'package:legia_gym_tracker/core/utilities/date_utils.dart';
import 'package:legia_gym_tracker/features/schedule/data/schedule_repository.dart';
import 'package:legia_gym_tracker/features/schedule/domain/streak_calculator.dart';

import 'helpers.dart';

var _id = 0;

/// Mon/Wed/Fri training, effective from [from].
List<ScheduleEntry> mwf(DateTime from) => [
      for (var d = 1; d <= 7; d++)
        ScheduleEntry(
          id: ++_id,
          weekday: d,
          isTraining: d == 1 || d == 3 || d == 5,
          templateId: null,
          effectiveFrom: from,
        ),
    ];

void main() {
  // 2026-06-01 is a Monday.
  final mon = DateTime(2026, 6, 1);
  final wed = addDays(mon, 2);
  final fri = addDays(mon, 4);

  test('rest days do not break the streak', () {
    final r = calculateStreak(
      schedule: mwf(mon),
      workoutDates: [mon, wed, fri],
      now: addDays(mon, 6, ).add(const Duration(hours: 20)), // Sunday evening
    );
    expect(r.current, 3);
    expect(r.longest, 3);
    expect(r.missedDays, isEmpty);
  });

  test('missing a scheduled day resets the streak', () {
    final r = calculateStreak(
      schedule: mwf(mon),
      workoutDates: [mon, fri, addDays(mon, 7)],
      now: addDays(mon, 7).add(const Duration(hours: 20)),
    );
    expect(r.missedDays, {wed});
    expect(r.current, 2); // Fri + next Mon
    expect(r.longest, 2);
  });

  test("today's scheduled workout is pending, not missed", () {
    final r = calculateStreak(
      schedule: mwf(mon),
      workoutDates: [mon],
      now: wed.add(const Duration(hours: 8)),
    );
    expect(r.current, 1);
    expect(r.missedDays, isEmpty);
    final resolver = ScheduleResolver(mwf(mon));
    expect(statusForDay(wed, r, resolver), DayStatus.pending);
    expect(statusForDay(fri, r, resolver), DayStatus.upcoming);
    expect(statusForDay(addDays(mon, 1), r, resolver), DayStatus.rest);
  });

  test('bonus workouts on rest days count towards the streak', () {
    final r = calculateStreak(
      schedule: mwf(mon),
      workoutDates: [mon, addDays(mon, 1), wed],
      now: wed.add(const Duration(hours: 20)),
    );
    expect(r.current, 3);
  });

  test('schedule changes only apply from their effective date', () {
    // Old plan: train every day. New plan from Wed: Mon/Wed/Fri.
    final old = [
      for (var d = 1; d <= 7; d++)
        ScheduleEntry(id: ++_id, weekday: d, isTraining: true, templateId: null, effectiveFrom: mon),
    ];
    final r = calculateStreak(
      schedule: [...old, ...mwf(wed)],
      workoutDates: [mon, wed, fri],
      now: addDays(mon, 5).add(const Duration(hours: 20)), // Saturday
    );
    // Tuesday was a training day under the old plan -> missed.
    expect(r.missedDays, {addDays(mon, 1)});
    // Thursday is a rest day under the new plan.
    expect(r.current, 2);
  });

  test('no schedule: streak counts workouts and never breaks', () {
    final r = calculateStreak(
      schedule: const [],
      workoutDates: [mon, addDays(mon, 10)],
      now: addDays(mon, 20),
    );
    expect(r.current, 2);
  });

  test('consistency percentages', () {
    final schedule = mwf(mon);
    final r = calculateStreak(
      schedule: schedule,
      workoutDates: [mon, fri],
      now: addDays(mon, 6),
    );
    final c = consistency(DateRange(mon, addDays(mon, 7)), r, ScheduleResolver(schedule));
    expect(c.scheduled, 3);
    expect(c.completed, 2);
    expect(c.percent, 67);
  });

  test('schedule repository stores versions', () async {
    final db = memoryDb();
    final repo = ScheduleRepository(db);
    await repo.saveWeek([
      for (var d = 1; d <= 7; d++) ScheduleDayInput(weekday: d, isTraining: d == 1),
    ], from: mon);
    await repo.saveWeek([
      for (var d = 1; d <= 7; d++) ScheduleDayInput(weekday: d, isTraining: d == 2),
    ], from: wed);
    // Saving twice on the same day replaces that version.
    await repo.saveWeek([
      for (var d = 1; d <= 7; d++) ScheduleDayInput(weekday: d, isTraining: d == 3),
    ], from: wed);
    final entries = await db.select(db.scheduleEntries).get();
    expect(entries.length, 14);
    final resolver = ScheduleResolver(entries);
    expect(resolver.planFor(mon).isTraining, isTrue);
    expect(resolver.planFor(addDays(mon, 7)).isTraining, isFalse);
    expect(resolver.planFor(addDays(wed, 7)).isTraining, isTrue);
    await db.close();
  });
}
