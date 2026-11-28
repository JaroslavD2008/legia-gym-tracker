import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../utilities/date_utils.dart';

/// A reminder to schedule at an absolute local time.
class ScheduledReminder {
  const ScheduledReminder(
      {required this.id, required this.at, required this.title, required this.body});
  final int id;
  final DateTime at;
  final String title;
  final String body;
}

/// Computes membership reminders: one per configured "days before"
/// value at [hour] local time. Reminders in the past are skipped.
List<ScheduledReminder> buildMembershipReminders({
  required DateTime expiration,
  required List<int> daysBefore,
  required int hour,
  required DateTime now,
  required String Function(int days) title,
  required String Function(int days) body,
}) {
  final result = <ScheduledReminder>[];
  final days = daysBefore.toSet().toList()..sort((a, b) => b.compareTo(a));
  for (var i = 0; i < days.length && i < NotificationIds.membershipMax; i++) {
    final day = addDays(dateOnly(expiration), -days[i]);
    final at = DateTime(day.year, day.month, day.day, hour);
    if (!at.isAfter(now)) continue;
    result.add(ScheduledReminder(
      id: NotificationIds.membershipBase + i,
      at: at,
      title: title(days[i]),
      body: body(days[i]),
    ));
  }
  return result;
}

abstract final class NotificationIds {
  static const membershipBase = 1000;
  static const membershipMax = 20;
  static const restTimer = 2000;
}

/// Abstraction so the rest of the app (and tests) do not depend on the plugin.
abstract class NotificationService {
  Future<void> init();
  Future<bool> requestPermission();
  Future<void> scheduleMembershipReminders(List<ScheduledReminder> reminders);
  Future<void> cancelMembershipReminders();
  Future<void> scheduleRestTimerDone(
      {required DateTime at, required String title, required String body, required bool sound, required bool vibrate});
  Future<void> cancelRestTimer();
}

class NoopNotificationService implements NotificationService {
  @override
  Future<void> init() async {}
  @override
  Future<bool> requestPermission() async => false;
  @override
  Future<void> scheduleMembershipReminders(List<ScheduledReminder> reminders) async {}
  @override
  Future<void> cancelMembershipReminders() async {}
  @override
  Future<void> scheduleRestTimerDone(
      {required DateTime at,
      required String title,
      required String body,
      required bool sound,
      required bool vibrate}) async {}
  @override
  Future<void> cancelRestTimer() async {}
}

class LocalNotificationService implements NotificationService {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const _membershipChannel = AndroidNotificationDetails(
    'membership_reminders',
    'Membership reminders',
    channelDescription: 'Reminders before your gym membership expires',
    importance: Importance.high,
    priority: Priority.high,
  );

  @override
  Future<void> init() async {
    if (_ready) return;
    try {
      tzdata.initializeTimeZones();
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
      );
      _ready = true;
    } catch (e) {
      debugPrint('Notifications unavailable: $e');
    }
  }

  @override
  Future<bool> requestPermission() async {
    if (!_ready) return false;
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (android != null) {
        return await android.requestNotificationsPermission() ?? false;
      }
      final ios = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      if (ios != null) {
        return await ios.requestPermissions(alert: true, sound: true, badge: false) ??
            false;
      }
    } catch (e) {
      debugPrint('Permission request failed: $e');
    }
    return false;
  }

  tz.TZDateTime _instant(DateTime local) => tz.TZDateTime.from(local.toUtc(), tz.UTC);

  @override
  Future<void> scheduleMembershipReminders(List<ScheduledReminder> reminders) async {
    if (!_ready) return;
    await cancelMembershipReminders();
    for (final r in reminders) {
      try {
        await _plugin.zonedSchedule(
          id: r.id,
          title: r.title,
          body: r.body,
          scheduledDate: _instant(r.at),
          notificationDetails: const NotificationDetails(
            android: _membershipChannel,
            iOS: DarwinNotificationDetails(),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      } catch (e) {
        debugPrint('Could not schedule reminder ${r.id}: $e');
      }
    }
  }

  @override
  Future<void> cancelMembershipReminders() async {
    if (!_ready) return;
    for (var i = 0; i < NotificationIds.membershipMax; i++) {
      await _plugin.cancel(id: NotificationIds.membershipBase + i);
    }
  }

  @override
  Future<void> scheduleRestTimerDone(
      {required DateTime at,
      required String title,
      required String body,
      required bool sound,
      required bool vibrate}) async {
    if (!_ready) return;
    // Channel sound/vibration are fixed once created, so each combination
    // gets its own channel.
    final channelId = 'rest_timer_${sound ? 's' : 'n'}${vibrate ? 'v' : 'n'}';
    try {
      await _plugin.zonedSchedule(
        id: NotificationIds.restTimer,
        title: title,
        body: body,
        scheduledDate: _instant(at),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            channelId,
            'Rest timer',
            channelDescription: 'Alerts when your rest period is over',
            importance: Importance.max,
            priority: Priority.max,
            playSound: sound,
            enableVibration: vibrate,
            silent: !sound && !vibrate,
            timeoutAfter: 60000,
          ),
          iOS: DarwinNotificationDetails(presentSound: sound),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
    } catch (e) {
      // Exact alarms may be unavailable; fall back to inexact delivery.
      try {
        await _plugin.zonedSchedule(
          id: NotificationIds.restTimer,
          title: title,
          body: body,
          scheduledDate: _instant(at),
          notificationDetails: NotificationDetails(
            android: AndroidNotificationDetails(channelId, 'Rest timer',
                playSound: sound, enableVibration: vibrate),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      } catch (e) {
        debugPrint('Could not schedule rest timer alert: $e');
      }
    }
  }

  @override
  Future<void> cancelRestTimer() async {
    if (!_ready) return;
    await _plugin.cancel(id: NotificationIds.restTimer);
  }
}
