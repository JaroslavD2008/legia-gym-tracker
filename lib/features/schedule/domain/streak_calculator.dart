import '../../../core/database/app_database.dart';
import '../../../core/utilities/date_utils.dart';

/// Plan for a single calendar day.
class DayPlan {
  const DayPlan({required this.isTraining, this.templateId});
  final bool isTraining;
  final int? templateId;

  static const rest = DayPlan(isTraining: false);
}

/// Resolves which schedule version applies on a given date. Each weekday has
/// its own history of versions; the latest version effective on or before the
/// date wins. Days before any schedule existed are rest days.
class ScheduleResolver {
  ScheduleResolver(Iterable<ScheduleEntry> entries)
      : _byWeekday = _index(entries);

  final Map<int, List<ScheduleEntry>> _byWeekday;

  static Map<int, List<ScheduleEntry>> _index(Iterable<ScheduleEntry> entries) {
    final map = <int, List<ScheduleEntry>>{};
    for (final e in entries) {
      (map[e.weekday] ??= []).add(e);
    }
    for (final list in map.values) {
      list.sort((a, b) => a.effectiveFrom.compareTo(b.effectiveFrom));
    }
    return map;
  }

  bool get isEmpty => _byWeekday.isEmpty;

  DateTime? get firstEffectiveDate {
    DateTime? first;
    for (final list in _byWeekday.values) {
      final d = dateOnly(list.first.effectiveFrom);
      if (first == null || d.isBefore(first)) first = d;
    }
    return first;
  }

  DayPlan planFor(DateTime day) {
    final list = _byWeekday[day.weekday];
    if (list == null) return DayPlan.rest;
    final d = dateOnly(day);
    ScheduleEntry? found;
    for (final e in list) {
      if (!dateOnly(e.effectiveFrom).isAfter(d)) {
        found = e;
      } else {
        break;
      }
    }
    if (found == null) return DayPlan.rest;
    return DayPlan(isTraining: found.isTraining, templateId: found.templateId);
  }

  /// The schedule currently in force, Monday (1) to Sunday (7).
  Map<int, DayPlan> weekPlan(DateTime onDate) {
    final monday = startOfWeek(onDate);
    // Resolve each weekday at the latest point we know of (the given date,
    // or the following occurrence for weekdays already passed this week).
    return {
      for (var i = 0; i < 7; i++)
        i + 1: planFor(
            addDays(monday, i).isBefore(dateOnly(onDate)) ? addDays(monday, i + 7) : addDays(monday, i)),
    };
  }
}

enum DayStatus { completed, missed, pending, upcoming, rest }

class StreakResult {
  const StreakResult({
    required this.current,
    required this.longest,
    required this.completedDays,
    required this.missedDays,
    required this.today,
  });

  /// Number of workouts in the current unbroken run.
  final int current;
  final int longest;
  final Set<DateTime> completedDays;
  final Set<DateTime> missedDays;
  final DateTime today;

  static StreakResult empty(DateTime today) => StreakResult(
      current: 0, longest: 0, completedDays: const {}, missedDays: const {}, today: today);
}

/// Streak rules:
/// * Every day with a completed workout adds 1 to the streak (scheduled or
///   bonus workout).
/// * A scheduled training day in the past without a workout resets it to 0.
/// * Rest days never break the streak.
/// * Today's scheduled workout is "pending" until the day is over.
StreakResult calculateStreak({
  required Iterable<ScheduleEntry> schedule,
  required Iterable<DateTime> workoutDates,
  required DateTime now,
}) {
  final todayDate = dateOnly(now);
  final resolver = ScheduleResolver(schedule);
  final completed = workoutDates.map(dateOnly).where((d) => !d.isAfter(todayDate)).toSet();

  DateTime? start = resolver.firstEffectiveDate;
  for (final d in completed) {
    if (start == null || d.isBefore(start)) start = d;
  }
  if (start == null) return StreakResult.empty(todayDate);

  var current = 0;
  var longest = 0;
  final missed = <DateTime>{};
  for (var d = start; !d.isAfter(todayDate); d = addDays(d, 1)) {
    if (completed.contains(d)) {
      current++;
      if (current > longest) longest = current;
    } else if (resolver.planFor(d).isTraining && d.isBefore(todayDate)) {
      missed.add(d);
      current = 0;
    }
  }
  return StreakResult(
    current: current,
    longest: longest,
    completedDays: completed,
    missedDays: missed,
    today: todayDate,
  );
}

DayStatus statusForDay(DateTime day, StreakResult streak, ScheduleResolver resolver) {
  final d = dateOnly(day);
  if (streak.completedDays.contains(d)) return DayStatus.completed;
  if (streak.missedDays.contains(d)) return DayStatus.missed;
  if (!resolver.planFor(d).isTraining) return DayStatus.rest;
  if (d == streak.today) return DayStatus.pending;
  if (d.isAfter(streak.today)) return DayStatus.upcoming;
  // Scheduled day before tracking started.
  return DayStatus.rest;
}

class ConsistencyStats {
  const ConsistencyStats({required this.scheduled, required this.completed});
  final int scheduled;
  final int completed;

  double get ratio => scheduled == 0 ? 0 : (completed / scheduled).clamp(0, 1).toDouble();
  int get percent => (ratio * 100).round();
}

/// Completion of scheduled days in [range]. Future days are excluded and today
/// only counts once it is done (so the number never drops during the day).
ConsistencyStats consistency(
    DateRange range, StreakResult streak, ScheduleResolver resolver,
    {bool includeFuture = false}) {
  var scheduled = 0;
  var done = 0;
  for (var d = range.start; d.isBefore(range.end); d = addDays(d, 1)) {
    if (!resolver.planFor(d).isTraining) continue;
    final isDone = streak.completedDays.contains(d);
    if (!includeFuture) {
      if (d.isAfter(streak.today)) continue;
      if (d == streak.today && !isDone) continue;
    }
    // Days before tracking began are not counted.
    if (d.isBefore(streak.today) && !isDone && !streak.missedDays.contains(d)) continue;
    scheduled++;
    if (isDone) done++;
  }
  return ConsistencyStats(scheduled: scheduled, completed: done);
}

/// Next scheduled training day on or after [from] within two weeks.
(DateTime, DayPlan)? nextScheduledDay(ScheduleResolver resolver, DateTime from,
    {Set<DateTime> skipDays = const {}}) {
  final start = dateOnly(from);
  for (var i = 0; i < 14; i++) {
    final d = addDays(start, i);
    if (skipDays.contains(d)) continue;
    final p = resolver.planFor(d);
    if (p.isTraining) return (d, p);
  }
  return null;
}
