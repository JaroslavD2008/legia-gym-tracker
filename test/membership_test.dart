import 'package:flutter_test/flutter_test.dart';
import 'package:legia_gym_tracker/core/notifications/notification_service.dart';
import 'package:legia_gym_tracker/features/membership/data/membership_repository.dart';

import 'helpers.dart';

void main() {
  test('status, countdown and expiry', () async {
    final db = memoryDb();
    final repo = MembershipRepository(db);
    final now = DateTime(2026, 6, 10, 15);
    expect(membershipStatus(await repo.getAll(), now).state, MembershipState.none);

    await repo.add(start: DateTime(2026, 6, 1), expiration: DateTime(2026, 6, 30));
    var s = membershipStatus(await repo.getAll(), now);
    expect(s.state, MembershipState.active);
    expect(s.daysRemaining, 20);

    s = membershipStatus(await repo.getAll(), DateTime(2026, 6, 25));
    expect(s.state, MembershipState.expiringSoon);
    s = membershipStatus(await repo.getAll(), DateTime(2026, 6, 30, 23));
    expect(s.state, MembershipState.expiresToday);
    s = membershipStatus(await repo.getAll(), DateTime(2026, 7, 2));
    expect(s.state, MembershipState.expired);
    expect(s.daysRemaining, -2);
    await db.close();
  });

  test('renewal keeps history and starts after the old period', () async {
    final db = memoryDb();
    final repo = MembershipRepository(db);
    await repo.add(start: DateTime(2026, 6, 1), expiration: DateTime(2026, 6, 30));
    await repo.renew(newExpiration: DateTime(2026, 7, 31), now: DateTime(2026, 6, 28));
    final all = await repo.getAll();
    expect(all.length, 2);
    final cur = currentMembership(all)!;
    expect(cur.startDate, DateTime(2026, 7, 1));
    expect(cur.expirationDate, DateTime(2026, 7, 31));

    // Renewing an expired membership starts today.
    await repo.renew(newExpiration: DateTime(2026, 9, 30), now: DateTime(2026, 8, 15));
    final latest = currentMembership(await repo.getAll())!;
    expect(latest.startDate, DateTime(2026, 8, 15));

    expect(() => repo.renew(newExpiration: DateTime(2026, 9, 1)), throwsArgumentError);
    expect(() => repo.add(start: DateTime(2026, 2, 2), expiration: DateTime(2026, 2, 1)),
        throwsArgumentError);
    await db.close();
  });

  test('editing the current expiration date', () async {
    final db = memoryDb();
    final repo = MembershipRepository(db);
    final id = await repo.add(start: DateTime(2026, 6, 1), expiration: DateTime(2026, 6, 30));
    await repo.update(id, start: DateTime(2026, 6, 1), expiration: DateTime(2026, 7, 15));
    expect(currentMembership(await repo.getAll())!.expirationDate, DateTime(2026, 7, 15));
    await db.close();
  });

  test('reminders default to 7 and 1 days before at the chosen hour', () {
    final reminders = buildMembershipReminders(
      expiration: DateTime(2026, 6, 30),
      daysBefore: const [7, 1],
      hour: 9,
      now: DateTime(2026, 6, 1),
      title: (d) => 't$d',
      body: (d) => 'b$d',
    );
    expect(reminders.map((r) => r.at), [DateTime(2026, 6, 23, 9), DateTime(2026, 6, 29, 9)]);
    expect(reminders.map((r) => r.id).toSet().length, 2);

    final late = buildMembershipReminders(
      expiration: DateTime(2026, 6, 30),
      daysBefore: const [7, 1],
      hour: 9,
      now: DateTime(2026, 6, 25),
      title: (d) => '',
      body: (d) => '',
    );
    expect(late.single.at, DateTime(2026, 6, 29, 9));
  });
}
