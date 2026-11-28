import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utilities/date_utils.dart';

enum MembershipState { none, active, expiringSoon, expiresToday, expired }

class MembershipStatus {
  const MembershipStatus({required this.state, this.current, this.daysRemaining});
  final MembershipState state;
  final Membership? current;

  /// Days until the expiration date (0 = expires today, negative = expired).
  final int? daysRemaining;

  /// Fraction of the current period already used (0..1).
  double get progress {
    final c = current;
    if (c == null) return 0;
    final total = daysBetween(c.startDate, c.expirationDate);
    if (total <= 0) return 1;
    final used = total - (daysRemaining ?? 0);
    return (used / total).clamp(0, 1).toDouble();
  }
}

/// The membership is valid through the whole expiration day.
MembershipStatus membershipStatus(List<Membership> all, DateTime now,
    {int soonThresholdDays = 7}) {
  final current = currentMembership(all);
  if (current == null) return const MembershipStatus(state: MembershipState.none);
  final days = daysBetween(now, current.expirationDate);
  final state = days < 0
      ? MembershipState.expired
      : days == 0
          ? MembershipState.expiresToday
          : days <= soonThresholdDays
              ? MembershipState.expiringSoon
              : MembershipState.active;
  return MembershipStatus(state: state, current: current, daysRemaining: days);
}

Membership? currentMembership(List<Membership> all) {
  Membership? cur;
  for (final m in all) {
    if (cur == null ||
        m.expirationDate.isAfter(cur.expirationDate) ||
        (m.expirationDate == cur.expirationDate && m.id > cur.id)) {
      cur = m;
    }
  }
  return cur;
}

class MembershipRepository {
  MembershipRepository(this._db);
  final AppDatabase _db;

  Stream<List<Membership>> watchAll() => (_db.select(_db.memberships)
        ..orderBy([(m) => OrderingTerm.desc(m.expirationDate), (m) => OrderingTerm.desc(m.id)]))
      .watch();

  Future<List<Membership>> getAll() => _db.select(_db.memberships).get();

  Future<int> add({required DateTime start, required DateTime expiration, String? note}) {
    _validate(start, expiration);
    return _db.into(_db.memberships).insert(MembershipsCompanion.insert(
          startDate: dateOnly(start),
          expirationDate: dateOnly(expiration),
          note: Value(_clean(note)),
        ));
  }

  /// Renewal keeps the previous period in history and starts a new one.
  /// The new period starts the day after the previous one ends, or today if
  /// it had already expired.
  Future<int> renew({required DateTime newExpiration, String? note, DateTime? now}) async {
    final all = await getAll();
    final cur = currentMembership(all);
    final todayDate = dateOnly(now ?? DateTime.now());
    var start = todayDate;
    if (cur != null) {
      final dayAfter = addDays(cur.expirationDate, 1);
      if (dayAfter.isAfter(todayDate)) start = dayAfter;
    }
    if (!dateOnly(newExpiration).isAfter(cur?.expirationDate ?? DateTime(1970))) {
      throw ArgumentError('New expiration must be after the current one');
    }
    if (dateOnly(newExpiration).isBefore(start)) start = todayDate;
    return add(start: start, expiration: newExpiration, note: note);
  }

  Future<void> update(int id,
      {required DateTime start, required DateTime expiration, String? note}) {
    _validate(start, expiration);
    return (_db.update(_db.memberships)..where((m) => m.id.equals(id))).write(
      MembershipsCompanion(
        startDate: Value(dateOnly(start)),
        expirationDate: Value(dateOnly(expiration)),
        note: Value(_clean(note)),
      ),
    );
  }

  Future<void> delete(int id) =>
      (_db.delete(_db.memberships)..where((m) => m.id.equals(id))).go();

  void _validate(DateTime start, DateTime expiration) {
    if (dateOnly(expiration).isBefore(dateOnly(start))) {
      throw ArgumentError('Expiration must not be before start');
    }
  }

  static String? _clean(String? s) => (s == null || s.trim().isEmpty) ? null : s.trim();
}
