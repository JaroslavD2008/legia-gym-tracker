import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../membership/application/membership_reminders.dart';
import '../data/settings_repository.dart';

/// Settings loaded before the first frame; overridden in `main.dart`.
final initialSettingsProvider = Provider<AppSettings>((ref) => const AppSettings());

final settingsProvider =
    NotifierProvider<SettingsController, AppSettings>(SettingsController.new);

class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.watch(initialSettingsProvider);

  /// Reloads settings from the database (after restoring a backup).
  Future<void> reload() async {
    state = await ref.read(settingsRepositoryProvider).load();
  }

  Future<void> update(AppSettings Function(AppSettings s) change) async {
    final previous = state;
    final next = change(state);
    state = next;
    await ref.read(settingsRepositoryProvider).save(next);
    final remindersChanged =
        previous.membershipRemindersEnabled != next.membershipRemindersEnabled ||
            previous.reminderHour != next.reminderHour ||
            previous.membershipReminderDays.join(',') !=
                next.membershipReminderDays.join(',');
    if (remindersChanged) {
      await ref.read(membershipRemindersProvider).sync();
    }
  }
}
