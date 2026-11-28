/// Strength maths shared by records, statistics and progress charts.
library;

/// Sets with more reps than this are excluded from 1RM estimates because the
/// formulas become unreliable for high-rep endurance sets.
const int maxRepsForEstimate = 12;

/// Epley estimated one-rep max. Returns 0 for sets that cannot be estimated.
double estimateOneRepMax(double weight, int reps) {
  if (weight <= 0 || reps <= 0 || reps > maxRepsForEstimate) return 0;
  if (reps == 1) return weight;
  return weight * (1 + reps / 30.0);
}

double setVolume(double weight, int reps) =>
    (weight > 0 && reps > 0) ? weight * reps : 0;

enum Trend { improved, maintained, decreased }

/// Compares two numbers with a small tolerance so float noise does not show
/// up as progress.
Trend compareValues(double current, double previous, {double tolerance = 0.01}) {
  if (current > previous + tolerance) return Trend.improved;
  if (current < previous - tolerance) return Trend.decreased;
  return Trend.maintained;
}

/// Compares a single set to the matching set of the previous workout.
/// Weight dominates; with equal weight more reps is an improvement.
Trend compareSet(
    {required double weight,
    required int reps,
    required double prevWeight,
    required int prevReps}) {
  final w = compareValues(weight, prevWeight);
  if (w != Trend.maintained) {
    // Heavier but with far fewer reps is judged by estimated strength.
    final e = estimateOneRepMax(weight, reps);
    final pe = estimateOneRepMax(prevWeight, prevReps);
    if (e > 0 && pe > 0) return compareValues(e, pe);
    return w;
  }
  if (reps > prevReps) return Trend.improved;
  if (reps < prevReps) return Trend.decreased;
  return Trend.maintained;
}
