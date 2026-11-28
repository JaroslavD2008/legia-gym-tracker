import 'package:flutter/material.dart';

import '../../../core/constants/enums.dart';
import '../../../core/database/app_database.dart';

@immutable
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.dark,
    this.weightUnit = WeightUnit.kg,
    this.defaultRestSeconds = 90,
    this.autoStartRestTimer = true,
    this.timerVibration = true,
    this.timerSound = true,
    this.membershipRemindersEnabled = true,
    this.membershipReminderDays = const [7, 1],
    this.reminderHour = 9,
  });

  final ThemeMode themeMode;
  final WeightUnit weightUnit;
  final int defaultRestSeconds;
  final bool autoStartRestTimer;
  final bool timerVibration;
  final bool timerSound;
  final bool membershipRemindersEnabled;
  final List<int> membershipReminderDays;
  final int reminderHour;

  AppSettings copyWith({
    ThemeMode? themeMode,
    WeightUnit? weightUnit,
    int? defaultRestSeconds,
    bool? autoStartRestTimer,
    bool? timerVibration,
    bool? timerSound,
    bool? membershipRemindersEnabled,
    List<int>? membershipReminderDays,
    int? reminderHour,
  }) =>
      AppSettings(
        themeMode: themeMode ?? this.themeMode,
        weightUnit: weightUnit ?? this.weightUnit,
        defaultRestSeconds: defaultRestSeconds ?? this.defaultRestSeconds,
        autoStartRestTimer: autoStartRestTimer ?? this.autoStartRestTimer,
        timerVibration: timerVibration ?? this.timerVibration,
        timerSound: timerSound ?? this.timerSound,
        membershipRemindersEnabled:
            membershipRemindersEnabled ?? this.membershipRemindersEnabled,
        membershipReminderDays: membershipReminderDays ?? this.membershipReminderDays,
        reminderHour: reminderHour ?? this.reminderHour,
      );

  Map<String, String> toMap() => {
        'themeMode': themeMode.name,
        'weightUnit': weightUnit.name,
        'defaultRestSeconds': '$defaultRestSeconds',
        'autoStartRestTimer': '$autoStartRestTimer',
        'timerVibration': '$timerVibration',
        'timerSound': '$timerSound',
        'membershipRemindersEnabled': '$membershipRemindersEnabled',
        'membershipReminderDays': membershipReminderDays.join(','),
        'reminderHour': '$reminderHour',
      };

  factory AppSettings.fromMap(Map<String, String> m) {
    const d = AppSettings();
    bool b(String k, bool def) => m[k] == null ? def : m[k] == 'true';
    int i(String k, int def) => int.tryParse(m[k] ?? '') ?? def;
    final days = m['membershipReminderDays'];
    return AppSettings(
      themeMode: enumByName(ThemeMode.values, m['themeMode'], d.themeMode),
      weightUnit: enumByName(WeightUnit.values, m['weightUnit'], d.weightUnit),
      defaultRestSeconds: i('defaultRestSeconds', d.defaultRestSeconds).clamp(10, 900),
      autoStartRestTimer: b('autoStartRestTimer', d.autoStartRestTimer),
      timerVibration: b('timerVibration', d.timerVibration),
      timerSound: b('timerSound', d.timerSound),
      membershipRemindersEnabled:
          b('membershipRemindersEnabled', d.membershipRemindersEnabled),
      membershipReminderDays: days == null
          ? d.membershipReminderDays
          : (days
                  .split(',')
                  .map(int.tryParse)
                  .whereType<int>()
                  .where((x) => x >= 0 && x <= 60)
                  .toSet()
                  .toList()
                ..sort((a, b) => b.compareTo(a))),
      reminderHour: i('reminderHour', d.reminderHour).clamp(0, 23),
    );
  }
}

class SettingsRepository {
  SettingsRepository(this._db);
  final AppDatabase _db;

  Future<AppSettings> load() async {
    final rows = await _db.select(_db.settingsEntries).get();
    return AppSettings.fromMap({for (final r in rows) r.key: r.value});
  }

  Future<void> save(AppSettings s) async {
    await _db.batch((b) {
      b.insertAllOnConflictUpdate(_db.settingsEntries, [
        for (final e in s.toMap().entries)
          SettingsEntriesCompanion.insert(key: e.key, value: e.value),
      ]);
    });
  }
}
