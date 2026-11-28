/// Domain enums persisted in the database by their [Enum.name].
///
/// Never rename an enum value without a database migration — the name is the
/// stored value.
library;

enum MuscleGroup { chest, back, shoulders, biceps, triceps, legs, abs, forearms, cardio }

enum Equipment { machine, dumbbell, barbell, cable, bodyweight, cardio, other }

enum WorkoutStatus { active, completed }

/// Kinds of personal records tracked per exercise.
///
/// * [maxWeight]   heaviest weight lifted for at least one rep.
/// * [estimatedOneRepMax] best Epley estimate from sets of 1–12 reps. This is
///   the "strength" record and the one used to judge real progress, because a
///   heavier set with far fewer reps does not necessarily mean you got stronger.
/// * [maxReps]     most repetitions in a single set (useful for bodyweight work).
/// * [bestSetVolume] highest weight × reps in a single set.
enum RecordType { maxWeight, estimatedOneRepMax, maxReps, bestSetVolume }

enum GoalType { maxWeight, estimatedOneRepMax, maxReps }

enum WeightUnit { kg, lb }

/// Allows lookup of enums from stored names without throwing.
T enumByName<T extends Enum>(List<T> values, String? name, T fallback) {
  if (name == null) return fallback;
  for (final v in values) {
    if (v.name == name) return v;
  }
  return fallback;
}
