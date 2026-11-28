import '../constants/enums.dart';

/// Built-in starting library. This is reference data, not user data — the
/// user can add, edit and archive exercises to match the real equipment at
/// their gym.
class SeedExercise {
  const SeedExercise(this.name, this.primary, this.equipment,
      [this.secondary = const []]);

  final String name;
  final MuscleGroup primary;
  final Equipment equipment;
  final List<MuscleGroup> secondary;
}

const _c = MuscleGroup.chest;
const _b = MuscleGroup.back;
const _s = MuscleGroup.shoulders;
const _bi = MuscleGroup.biceps;
const _t = MuscleGroup.triceps;
const _l = MuscleGroup.legs;
const _a = MuscleGroup.abs;
const _f = MuscleGroup.forearms;
const _cardio = MuscleGroup.cardio;

const seedExercises = <SeedExercise>[
  // Chest
  SeedExercise('Bench Press', _c, Equipment.barbell, [_t, _s]),
  SeedExercise('Incline Bench Press', _c, Equipment.barbell, [_s, _t]),
  SeedExercise('Decline Bench Press', _c, Equipment.barbell, [_t]),
  SeedExercise('Dumbbell Bench Press', _c, Equipment.dumbbell, [_t, _s]),
  SeedExercise('Incline Dumbbell Press', _c, Equipment.dumbbell, [_s, _t]),
  SeedExercise('Dumbbell Fly', _c, Equipment.dumbbell),
  SeedExercise('Chest Press Machine', _c, Equipment.machine, [_t]),
  SeedExercise('Pec Deck', _c, Equipment.machine),
  SeedExercise('Cable Crossover', _c, Equipment.cable),
  SeedExercise('Push-Up', _c, Equipment.bodyweight, [_t, _s]),
  SeedExercise('Chest Dip', _c, Equipment.bodyweight, [_t]),
  // Back
  SeedExercise('Deadlift', _b, Equipment.barbell, [_l, _f]),
  SeedExercise('Barbell Row', _b, Equipment.barbell, [_bi]),
  SeedExercise('Pull-Up', _b, Equipment.bodyweight, [_bi]),
  SeedExercise('Chin-Up', _b, Equipment.bodyweight, [_bi]),
  SeedExercise('Lat Pulldown', _b, Equipment.cable, [_bi]),
  SeedExercise('Seated Cable Row', _b, Equipment.cable, [_bi]),
  SeedExercise('One-Arm Dumbbell Row', _b, Equipment.dumbbell, [_bi]),
  SeedExercise('T-Bar Row', _b, Equipment.barbell, [_bi]),
  SeedExercise('Machine Row', _b, Equipment.machine, [_bi]),
  SeedExercise('Straight-Arm Pulldown', _b, Equipment.cable),
  SeedExercise('Back Extension', _b, Equipment.bodyweight, [_l]),
  // Shoulders
  SeedExercise('Overhead Press', _s, Equipment.barbell, [_t]),
  SeedExercise('Seated Dumbbell Press', _s, Equipment.dumbbell, [_t]),
  SeedExercise('Shoulder Press Machine', _s, Equipment.machine, [_t]),
  SeedExercise('Lateral Raise', _s, Equipment.dumbbell),
  SeedExercise('Cable Lateral Raise', _s, Equipment.cable),
  SeedExercise('Front Raise', _s, Equipment.dumbbell),
  SeedExercise('Reverse Pec Deck', _s, Equipment.machine, [_b]),
  SeedExercise('Face Pull', _s, Equipment.cable, [_b]),
  SeedExercise('Barbell Shrug', _s, Equipment.barbell, [_b]),
  // Biceps
  SeedExercise('Barbell Curl', _bi, Equipment.barbell, [_f]),
  SeedExercise('Dumbbell Curl', _bi, Equipment.dumbbell, [_f]),
  SeedExercise('Hammer Curl', _bi, Equipment.dumbbell, [_f]),
  SeedExercise('Preacher Curl', _bi, Equipment.machine),
  SeedExercise('Cable Curl', _bi, Equipment.cable),
  SeedExercise('Incline Dumbbell Curl', _bi, Equipment.dumbbell),
  // Triceps
  SeedExercise('Triceps Pushdown', _t, Equipment.cable),
  SeedExercise('Overhead Cable Extension', _t, Equipment.cable),
  SeedExercise('Skull Crusher', _t, Equipment.barbell),
  SeedExercise('Close-Grip Bench Press', _t, Equipment.barbell, [_c]),
  SeedExercise('Triceps Dip', _t, Equipment.bodyweight, [_c]),
  SeedExercise('Dumbbell Overhead Extension', _t, Equipment.dumbbell),
  // Legs
  SeedExercise('Back Squat', _l, Equipment.barbell, [_a]),
  SeedExercise('Front Squat', _l, Equipment.barbell, [_a]),
  SeedExercise('Leg Press', _l, Equipment.machine),
  SeedExercise('Hack Squat', _l, Equipment.machine),
  SeedExercise('Romanian Deadlift', _l, Equipment.barbell, [_b]),
  SeedExercise('Leg Extension', _l, Equipment.machine),
  SeedExercise('Lying Leg Curl', _l, Equipment.machine),
  SeedExercise('Seated Leg Curl', _l, Equipment.machine),
  SeedExercise('Walking Lunge', _l, Equipment.dumbbell),
  SeedExercise('Bulgarian Split Squat', _l, Equipment.dumbbell),
  SeedExercise('Hip Thrust', _l, Equipment.barbell),
  SeedExercise('Standing Calf Raise', _l, Equipment.machine),
  SeedExercise('Seated Calf Raise', _l, Equipment.machine),
  SeedExercise('Hip Abductor', _l, Equipment.machine),
  SeedExercise('Hip Adductor', _l, Equipment.machine),
  SeedExercise('Goblet Squat', _l, Equipment.dumbbell),
  // Abs
  SeedExercise('Crunch', _a, Equipment.bodyweight),
  SeedExercise('Hanging Leg Raise', _a, Equipment.bodyweight),
  SeedExercise('Cable Crunch', _a, Equipment.cable),
  SeedExercise('Plank', _a, Equipment.bodyweight),
  SeedExercise('Ab Crunch Machine', _a, Equipment.machine),
  SeedExercise('Russian Twist', _a, Equipment.bodyweight),
  SeedExercise('Ab Wheel Rollout', _a, Equipment.other),
  // Forearms
  SeedExercise('Wrist Curl', _f, Equipment.dumbbell),
  SeedExercise('Reverse Wrist Curl', _f, Equipment.dumbbell),
  SeedExercise("Farmer's Walk", _f, Equipment.dumbbell, [_s]),
  // Cardio
  SeedExercise('Treadmill', _cardio, Equipment.cardio),
  SeedExercise('Stationary Bike', _cardio, Equipment.cardio),
  SeedExercise('Rowing Machine', _cardio, Equipment.cardio, [_b]),
  SeedExercise('Elliptical', _cardio, Equipment.cardio),
  SeedExercise('Stair Climber', _cardio, Equipment.cardio, [_l]),
];
