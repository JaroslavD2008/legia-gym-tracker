import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../l10n/app_localizations.dart';
import '../../settings/application/settings_controller.dart';

@immutable
class RestTimerState {
  const RestTimerState({
    required this.totalSeconds,
    this.endsAt,
    this.pausedRemaining,
    this.finishedAt,
  });

  final int totalSeconds;
  final DateTime? endsAt;
  final Duration? pausedRemaining;

  /// Set when the timer ran out, until it is started or dismissed again.
  final DateTime? finishedAt;

  bool get isRunning => endsAt != null;
  bool get isPaused => pausedRemaining != null;
  bool get isActive => isRunning || isPaused;
  bool get isFinished => finishedAt != null;

  Duration remaining([DateTime? now]) {
    if (pausedRemaining != null) return pausedRemaining!;
    if (endsAt == null) return Duration(seconds: totalSeconds);
    final r = endsAt!.difference(now ?? DateTime.now());
    return r.isNegative ? Duration.zero : r;
  }

  double progress([DateTime? now]) {
    if (totalSeconds <= 0) return 0;
    return 1 - remaining(now).inMilliseconds / (totalSeconds * 1000);
  }
}

final restTimerProvider =
    NotifierProvider<RestTimerController, RestTimerState>(RestTimerController.new);

class RestTimerController extends Notifier<RestTimerState> {
  Timer? _timer;
  AppLifecycleListener? _lifecycle;
  bool _inBackground = false;

  @override
  RestTimerState build() {
    ref.onDispose(() {
      _timer?.cancel();
      _lifecycle?.dispose();
    });
    try {
      _lifecycle = AppLifecycleListener(
        onHide: _onBackground,
        onShow: _onForeground,
      );
    } catch (_) {
      // No binding (e.g. in pure unit tests).
    }
    return RestTimerState(totalSeconds: ref.read(settingsProvider).defaultRestSeconds);
  }

  void start([int? seconds]) {
    final s = (seconds ?? state.totalSeconds).clamp(5, 3600);
    state = RestTimerState(
      totalSeconds: s,
      endsAt: DateTime.now().add(Duration(seconds: s)),
    );
    _arm();
  }

  void pause() {
    if (!state.isRunning) return;
    _timer?.cancel();
    state = RestTimerState(
        totalSeconds: state.totalSeconds, pausedRemaining: state.remaining());
    _cancelNotification();
  }

  void resume() {
    final r = state.pausedRemaining;
    if (r == null) return;
    state = RestTimerState(totalSeconds: state.totalSeconds, endsAt: DateTime.now().add(r));
    _arm();
  }

  void reset() {
    _timer?.cancel();
    _cancelNotification();
    state = RestTimerState(totalSeconds: state.totalSeconds);
  }

  void setDuration(int seconds) {
    final s = seconds.clamp(5, 3600);
    if (state.isActive) {
      start(s);
    } else {
      state = RestTimerState(totalSeconds: s);
    }
  }

  /// Adds (or with a negative value removes) time from a running timer.
  void adjust(int seconds) {
    if (state.isRunning) {
      final newEnd = state.endsAt!.add(Duration(seconds: seconds));
      if (!newEnd.isAfter(DateTime.now())) {
        _finish();
        return;
      }
      state = RestTimerState(
        totalSeconds: (state.totalSeconds + seconds).clamp(5, 3600),
        endsAt: newEnd,
      );
      _arm();
    } else if (state.isPaused) {
      final r = state.pausedRemaining! + Duration(seconds: seconds);
      state = RestTimerState(
        totalSeconds: (state.totalSeconds + seconds).clamp(5, 3600),
        pausedRemaining: r.isNegative ? Duration.zero : r,
      );
    } else {
      setDuration(state.totalSeconds + seconds);
    }
  }

  void dismissFinished() {
    if (state.isFinished) state = RestTimerState(totalSeconds: state.totalSeconds);
  }

  void _arm() {
    _timer?.cancel();
    final end = state.endsAt;
    if (end == null) return;
    _timer = Timer(end.difference(DateTime.now()), _finish);
    if (_inBackground) _scheduleNotification();
  }

  void _finish() {
    _timer?.cancel();
    state = RestTimerState(totalSeconds: state.totalSeconds, finishedAt: DateTime.now());
    if (!_inBackground) {
      final settings = ref.read(settingsProvider);
      if (settings.timerVibration) {
        HapticFeedback.heavyImpact();
        Future.delayed(const Duration(milliseconds: 180), HapticFeedback.heavyImpact);
        HapticFeedback.vibrate();
      }
      if (settings.timerSound) SystemSound.play(SystemSoundType.alert);
    }
  }

  void _onBackground() {
    _inBackground = true;
    if (state.isRunning) _scheduleNotification();
  }

  void _onForeground() {
    _inBackground = false;
    _cancelNotification();
    if (state.isRunning && !state.endsAt!.isAfter(DateTime.now())) _finish();
  }

  void _scheduleNotification() {
    final end = state.endsAt;
    if (end == null) return;
    final settings = ref.read(settingsProvider);
    final l = lookupAppLocalizations(const Locale('en'));
    ref.read(notificationServiceProvider).scheduleRestTimerDone(
          at: end,
          title: l.notifRestOverTitle,
          body: l.notifRestOverBody,
          sound: settings.timerSound,
          vibrate: settings.timerVibration,
        );
  }

  void _cancelNotification() {
    ref.read(notificationServiceProvider).cancelRestTimer();
  }
}
