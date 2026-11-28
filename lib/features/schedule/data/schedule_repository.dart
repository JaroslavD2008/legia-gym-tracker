import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utilities/date_utils.dart';

class ScheduleDayInput {
  const ScheduleDayInput(
      {required this.weekday, required this.isTraining, this.templateId});
  final int weekday;
  final bool isTraining;
  final int? templateId;
}

class ScheduleRepository {
  ScheduleRepository(this._db);
  final AppDatabase _db;

  Stream<List<ScheduleEntry>> watchAll() => (_db.select(_db.scheduleEntries)
        ..orderBy([(e) => OrderingTerm.asc(e.effectiveFrom), (e) => OrderingTerm.asc(e.weekday)]))
      .watch();

  /// Saves the weekly plan as a new version effective from [from] (today by
  /// default). Earlier versions are kept so past days keep being judged by
  /// the plan that was active back then.
  Future<void> saveWeek(List<ScheduleDayInput> days, {DateTime? from}) {
    final effective = dateOnly(from ?? DateTime.now());
    return _db.transaction(() async {
      await (_db.delete(_db.scheduleEntries)
            ..where((e) => e.effectiveFrom.equals(effective)))
          .go();
      await _db.batch((b) {
        b.insertAll(_db.scheduleEntries, [
          for (final d in days)
            ScheduleEntriesCompanion.insert(
              weekday: d.weekday,
              isTraining: d.isTraining,
              templateId: Value(d.isTraining ? d.templateId : null),
              effectiveFrom: effective,
            ),
        ]);
      });
    });
  }
}
