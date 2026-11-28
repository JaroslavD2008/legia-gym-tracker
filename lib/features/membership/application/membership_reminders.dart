import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/notifications/notification_service.dart';
import '../../../core/providers.dart';
import '../../../l10n/app_localizations.dart';
import '../../settings/application/settings_controller.dart';
import '../data/membership_repository.dart';

final membershipRemindersProvider = Provider((ref) => MembershipReminderSync(ref));

/// Re-schedules local reminders for the current membership. Called on app
/// start and whenever the membership or reminder settings change.
class MembershipReminderSync {
  MembershipReminderSync(this._ref);
  final Ref _ref;

  Future<void> sync() async {
    final notifications = _ref.read(notificationServiceProvider);
    final settings = _ref.read(settingsProvider);
    final all = await _ref.read(membershipRepositoryProvider).getAll();
    final current = currentMembership(all);
    if (!settings.membershipRemindersEnabled || current == null) {
      await notifications.cancelMembershipReminders();
      return;
    }
    final l = lookupAppLocalizations(const Locale('en'));
    final reminders = buildMembershipReminders(
      expiration: current.expirationDate,
      daysBefore: settings.membershipReminderDays,
      hour: settings.reminderHour,
      now: DateTime.now(),
      title: (d) => d == 0 ? l.notifMembershipTodayTitle : l.notifMembershipTitle,
      body: (d) => d == 0 ? l.notifMembershipTodayBody : l.notifMembershipBody(d),
    );
    await notifications.scheduleMembershipReminders(reminders);
  }
}
