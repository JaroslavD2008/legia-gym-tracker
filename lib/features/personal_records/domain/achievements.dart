import '../../../core/constants/enums.dart';
import '../../../core/database/app_database.dart';
import '../../../shared/models/workout_detail.dart';

enum AchievementKind { workouts, streak, volume, records }

class Achievement {
  const Achievement({
    required this.id,
    required this.kind,
    required this.threshold,
    required this.progress,
  });

  final String id;
  final AchievementKind kind;
  final double threshold;
  final double progress;

  bool get unlocked => progress >= threshold;
  double get ratio => threshold == 0 ? 1 : (progress / threshold).clamp(0, 1).toDouble();
}

/// Achievements derived purely from recorded data.
List<Achievement> computeAchievements({
  required List<WorkoutDetail> workouts,
  required int longestStreak,
  required List<PersonalRecord> records,
}) {
  final count = workouts.length.toDouble();
  final volume = workouts.fold(0.0, (a, w) => a + w.volume);
  final improved = records
      .where((r) => r.previousValue != null && r.type == RecordType.estimatedOneRepMax)
      .length
      .toDouble();
  return [
    for (final n in [1, 10, 25, 50, 100, 250, 500])
      Achievement(id: 'workouts_$n', kind: AchievementKind.workouts, threshold: n.toDouble(), progress: count),
    for (final n in [3, 7, 14, 30, 60, 100])
      Achievement(
          id: 'streak_$n', kind: AchievementKind.streak, threshold: n.toDouble(), progress: longestStreak.toDouble()),
    for (final t in [1000, 10000, 100000, 1000000])
      Achievement(id: 'volume_$t', kind: AchievementKind.volume, threshold: t.toDouble(), progress: volume),
    for (final n in [1, 10, 25, 50])
      Achievement(id: 'records_$n', kind: AchievementKind.records, threshold: n.toDouble(), progress: improved),
  ];
}
