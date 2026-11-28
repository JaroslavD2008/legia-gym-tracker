import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../core/database/app_database.dart';

class BackupFormatException implements Exception {
  BackupFormatException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Full JSON backup / restore of the local database, plus CSV export.
class BackupService {
  BackupService(this._db);
  final AppDatabase _db;

  static const appId = 'legia_gym_tracker';
  static const formatVersion = 1;

  Future<Map<String, dynamic>> buildBackup() async {
    List<Map<String, dynamic>> rows<T extends DataClass>(List<T> list) =>
        [for (final r in list) r.toJson()];
    return {
      'app': appId,
      'format': formatVersion,
      'schemaVersion': _db.schemaVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'tables': {
        'exercises': rows(await _db.select(_db.exercises).get()),
        'workoutTemplates': rows(await _db.select(_db.workoutTemplates).get()),
        'templateExercises': rows(await _db.select(_db.templateExercises).get()),
        'workouts': rows(await _db.select(_db.workouts).get()),
        'workoutExercises': rows(await _db.select(_db.workoutExercises).get()),
        'workoutSets': rows(await _db.select(_db.workoutSets).get()),
        'scheduleEntries': rows(await _db.select(_db.scheduleEntries).get()),
        'personalRecords': rows(await _db.select(_db.personalRecords).get()),
        'goals': rows(await _db.select(_db.goals).get()),
        'memberships': rows(await _db.select(_db.memberships).get()),
        'settingsEntries': rows(await _db.select(_db.settingsEntries).get()),
      },
    };
  }

  Future<File> exportJsonFile() async {
    final data = await buildBackup();
    final dir = await getTemporaryDirectory();
    final stamp = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
    final file = File(p.join(dir.path, 'legia_gym_backup_$stamp.json'));
    await file.writeAsString(const JsonEncoder.withIndent(' ').convert(data));
    return file;
  }

  /// One row per completed set, for spreadsheets.
  Future<File> exportCsvFile() async {
    final q = _db.select(_db.workouts).join([
      innerJoin(_db.workoutExercises, _db.workoutExercises.workoutId.equalsExp(_db.workouts.id)),
      innerJoin(_db.exercises, _db.exercises.id.equalsExp(_db.workoutExercises.exerciseId)),
      innerJoin(_db.workoutSets, _db.workoutSets.workoutExerciseId.equalsExp(_db.workoutExercises.id)),
    ])
      ..where(_db.workoutSets.completed.equals(true))
      ..orderBy([
        OrderingTerm.asc(_db.workouts.startedAt),
        OrderingTerm.asc(_db.workoutExercises.position),
        OrderingTerm.asc(_db.workoutSets.position),
      ]);
    final rows = await q.get();
    String esc(String s) => '"${s.replaceAll('"', '""')}"';
    final buf = StringBuffer('date,workout,exercise,muscle,set,weight_kg,reps\n');
    final fmt = DateFormat('yyyy-MM-dd HH:mm');
    for (final r in rows) {
      final w = r.readTable(_db.workouts);
      final e = r.readTable(_db.exercises);
      final s = r.readTable(_db.workoutSets);
      buf.writeln([
        fmt.format(w.startedAt),
        esc(w.name),
        esc(e.name),
        e.primaryMuscle.name,
        s.position + 1,
        s.weight,
        s.reps,
      ].join(','));
    }
    final dir = await getTemporaryDirectory();
    final stamp = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
    final file = File(p.join(dir.path, 'legia_gym_sets_$stamp.csv'));
    await file.writeAsString(buf.toString());
    return file;
  }

  /// Validates a backup and returns the number of workouts it contains.
  int validate(Map<String, dynamic> data) {
    if (data['app'] != appId || data['tables'] is! Map) {
      throw BackupFormatException('Not a Legia Gym Tracker backup file');
    }
    final format = data['format'];
    if (format is! int || format > formatVersion) {
      throw BackupFormatException('Backup was created by a newer app version');
    }
    final tables = data['tables'] as Map;
    return (tables['workouts'] as List?)?.length ?? 0;
  }

  /// Replaces all local data with the backup in a single transaction. If
  /// anything fails nothing is changed.
  Future<void> restore(Map<String, dynamic> data) async {
    validate(data);
    final t = (data['tables'] as Map).cast<String, dynamic>();
    List<Map<String, dynamic>> list(String key) =>
        ((t[key] as List?) ?? const []).cast<Map>().map((m) => m.cast<String, dynamic>()).toList();

    await _db.transaction(() async {
      for (final table in _db.orderedTables.reversed) {
        await _db.delete(table).go();
      }
      await _db.batch((b) {
        b.insertAll(_db.exercises, list('exercises').map(Exercise.fromJson));
        b.insertAll(_db.workoutTemplates, list('workoutTemplates').map(WorkoutTemplate.fromJson));
        b.insertAll(_db.templateExercises, list('templateExercises').map(TemplateExercise.fromJson));
        b.insertAll(_db.workouts, list('workouts').map(Workout.fromJson));
        b.insertAll(_db.workoutExercises, list('workoutExercises').map(WorkoutExercise.fromJson));
        b.insertAll(_db.workoutSets, list('workoutSets').map(WorkoutSet.fromJson));
        b.insertAll(_db.scheduleEntries, list('scheduleEntries').map(ScheduleEntry.fromJson));
        b.insertAll(_db.personalRecords, list('personalRecords').map(PersonalRecord.fromJson));
        b.insertAll(_db.goals, list('goals').map(Goal.fromJson));
        b.insertAll(_db.memberships, list('memberships').map(Membership.fromJson));
        b.insertAll(_db.settingsEntries, list('settingsEntries').map(SettingRow.fromJson));
      });
    });
  }
}
