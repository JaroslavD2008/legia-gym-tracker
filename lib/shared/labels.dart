import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/constants/enums.dart';
import '../l10n/app_localizations.dart';

extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
  String get localeName => Localizations.localeOf(this).toLanguageTag();
}

String muscleLabel(AppLocalizations l, MuscleGroup m) => switch (m) {
      MuscleGroup.chest => l.muscleChest,
      MuscleGroup.back => l.muscleBack,
      MuscleGroup.shoulders => l.muscleShoulders,
      MuscleGroup.biceps => l.muscleBiceps,
      MuscleGroup.triceps => l.muscleTriceps,
      MuscleGroup.legs => l.muscleLegs,
      MuscleGroup.abs => l.muscleAbs,
      MuscleGroup.forearms => l.muscleForearms,
      MuscleGroup.cardio => l.muscleCardio,
    };

IconData muscleIcon(MuscleGroup m) => switch (m) {
      MuscleGroup.chest => Icons.shield_outlined,
      MuscleGroup.back => Icons.view_agenda_outlined,
      MuscleGroup.shoulders => Icons.architecture,
      MuscleGroup.biceps => Icons.fitness_center,
      MuscleGroup.triceps => Icons.change_history,
      MuscleGroup.legs => Icons.directions_walk,
      MuscleGroup.abs => Icons.grid_view,
      MuscleGroup.forearms => Icons.back_hand_outlined,
      MuscleGroup.cardio => Icons.favorite_outline,
    };

String equipmentLabel(AppLocalizations l, Equipment e) => switch (e) {
      Equipment.machine => l.equipMachine,
      Equipment.dumbbell => l.equipDumbbell,
      Equipment.barbell => l.equipBarbell,
      Equipment.cable => l.equipCable,
      Equipment.bodyweight => l.equipBodyweight,
      Equipment.cardio => l.equipCardio,
      Equipment.other => l.equipOther,
    };

String recordTypeLabel(AppLocalizations l, RecordType t) => switch (t) {
      RecordType.maxWeight => l.recordMaxWeight,
      RecordType.estimatedOneRepMax => l.recordE1rm,
      RecordType.maxReps => l.recordMaxReps,
      RecordType.bestSetVolume => l.recordSetVolume,
    };

String goalTypeLabel(AppLocalizations l, GoalType t) => switch (t) {
      GoalType.maxWeight => l.recordMaxWeight,
      GoalType.estimatedOneRepMax => l.recordE1rm,
      GoalType.maxReps => l.recordMaxReps,
    };

String weekdayShort(BuildContext context, int weekday) {
  // 2024-01-01 was a Monday.
  final d = DateTime(2024, 1, weekday);
  return DateFormat.E(context.localeName).format(d);
}

String weekdayLong(BuildContext context, int weekday) {
  final d = DateTime(2024, 1, weekday);
  return DateFormat.EEEE(context.localeName).format(d);
}

String fmtDate(BuildContext context, DateTime d) =>
    DateFormat.yMMMd(context.localeName).format(d);

String fmtDateShort(BuildContext context, DateTime d) =>
    DateFormat.MMMd(context.localeName).format(d);

String fmtDateTime(BuildContext context, DateTime d) =>
    '${DateFormat.yMMMd(context.localeName).format(d)} · ${DateFormat.Hm(context.localeName).format(d)}';

String fmtWeekdayDate(BuildContext context, DateTime d) =>
    DateFormat.MMMEd(context.localeName).format(d);

String fmtMonthYear(BuildContext context, DateTime d) =>
    DateFormat.yMMMM(context.localeName).format(d);

String fmtTime(BuildContext context, DateTime d) =>
    DateFormat.Hm(context.localeName).format(d);
