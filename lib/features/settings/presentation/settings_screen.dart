import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/enums.dart';
import '../../../core/providers.dart';
import '../../../core/utilities/units.dart';
import '../../../shared/labels.dart';
import '../../../shared/widgets/common.dart';
import '../../membership/application/membership_reminders.dart';
import '../../membership/presentation/membership_screen.dart';
import '../../rest_timer/application/rest_timer_controller.dart';
import '../../rest_timer/presentation/rest_timer_widgets.dart';
import '../../schedule/presentation/schedule_screen.dart';
import '../application/settings_controller.dart';
import '../data/backup_service.dart';

final backupServiceProvider = Provider((ref) => BackupService(ref.watch(databaseProvider)));

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _busy = false;

  Future<void> _share(Future<dynamic> Function() makeFile, String subject) async {
    final l = context.l10n;
    setState(() => _busy = true);
    try {
      final file = await makeFile();
      await SharePlus.instance.share(ShareParams(files: [XFile(file.path)], subject: subject));
    } catch (e) {
      if (mounted) showSnack(context, l.genericError('$e'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _import() async {
    final l = context.l10n;
    final backup = ref.read(backupServiceProvider);
    try {
      final files = await FilePicker.pickFiles(type: FileType.custom, allowedExtensions: ['json']);
      if (files.isEmpty || !mounted) return;
      final bytes = await files.first.readAsBytes();
      final data = jsonDecode(utf8.decode(bytes));
      if (data is! Map<String, dynamic>) throw BackupFormatException(l.invalidBackup);
      final workouts = backup.validate(data);
      if (!mounted) return;
      final ok = await confirmDialog(context,
          title: l.restoreBackupTitle,
          message: l.restoreBackupMessage(workouts),
          confirmLabel: l.restore,
          destructive: true);
      if (!ok) return;
      setState(() => _busy = true);
      await backup.restore(data);
      await ref.read(recordsRepositoryProvider).recompute();
      await ref.read(settingsProvider.notifier).reload();
      await ref.read(membershipRemindersProvider).sync();
      if (mounted) showSnack(context, l.backupRestored);
    } on FormatException {
      if (mounted) showSnack(context, l.invalidBackup);
    } on BackupFormatException catch (e) {
      if (mounted) showSnack(context, e.message);
    } catch (e) {
      if (mounted) showSnack(context, l.genericError('$e'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final s = ref.watch(settingsProvider);
    final ctrl = ref.read(settingsProvider.notifier);

    Widget header(String t) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 6),
          child: Text(t.toUpperCase(),
              style: theme.textTheme.labelMedium
                  ?.copyWith(color: theme.colorScheme.primary, letterSpacing: 1.1, fontWeight: FontWeight.w800)),
        );

    return Scaffold(
      appBar: AppBar(
        title: Text(l.settings),
        bottom: _busy
            ? const PreferredSize(preferredSize: Size.fromHeight(3), child: LinearProgressIndicator(minHeight: 3))
            : null,
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          header(l.appearance),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<ThemeMode>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: ThemeMode.dark, icon: const Icon(Icons.dark_mode), label: Text(l.themeDark)),
                ButtonSegment(value: ThemeMode.light, icon: const Icon(Icons.light_mode), label: Text(l.themeLight)),
                ButtonSegment(value: ThemeMode.system, icon: const Icon(Icons.brightness_auto), label: Text(l.themeSystem)),
              ],
              selected: {s.themeMode},
              onSelectionChanged: (v) => ctrl.update((x) => x.copyWith(themeMode: v.first)),
            ),
          ),
          header(l.units),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<WeightUnit>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: WeightUnit.kg, label: Text(l.kilograms)),
                ButtonSegment(value: WeightUnit.lb, label: Text(l.pounds)),
              ],
              selected: {s.weightUnit},
              onSelectionChanged: (v) => ctrl.update((x) => x.copyWith(weightUnit: v.first)),
            ),
          ),
          header(l.restTimer),
          ListTile(
            title: Text(l.defaultRestTime),
            subtitle: Text(formatClock(Duration(seconds: s.defaultRestSeconds))),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(
                icon: const Icon(Icons.remove),
                onPressed: s.defaultRestSeconds <= 15
                    ? null
                    : () {
                        final v = s.defaultRestSeconds - 15;
                        ctrl.update((x) => x.copyWith(defaultRestSeconds: v));
                        ref.read(restTimerProvider.notifier).setDuration(v);
                      },
              ),
              IconButton(
                icon: const Icon(Icons.add),
                onPressed: s.defaultRestSeconds >= 600
                    ? null
                    : () {
                        final v = s.defaultRestSeconds + 15;
                        ctrl.update((x) => x.copyWith(defaultRestSeconds: v));
                        ref.read(restTimerProvider.notifier).setDuration(v);
                      },
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(spacing: 8, children: [
              for (final p in timerPresets)
                ChoiceChip(
                  label: Text(formatClock(Duration(seconds: p))),
                  selected: s.defaultRestSeconds == p,
                  onSelected: (_) {
                    ctrl.update((x) => x.copyWith(defaultRestSeconds: p));
                    ref.read(restTimerProvider.notifier).setDuration(p);
                  },
                ),
            ]),
          ),
          SwitchListTile(
            title: Text(l.autoStartRest),
            subtitle: Text(l.autoStartRestHint),
            value: s.autoStartRestTimer,
            onChanged: (v) => ctrl.update((x) => x.copyWith(autoStartRestTimer: v)),
          ),
          SwitchListTile(
            title: Text(l.vibration),
            value: s.timerVibration,
            onChanged: (v) => ctrl.update((x) => x.copyWith(timerVibration: v)),
          ),
          SwitchListTile(
            title: Text(l.sound),
            value: s.timerSound,
            onChanged: (v) => ctrl.update((x) => x.copyWith(timerSound: v)),
          ),
          ListTile(
            leading: const Icon(Icons.timer_outlined),
            title: Text(l.openRestTimer),
            onTap: () => showRestTimerSheet(context),
          ),
          header(l.notifications),
          SwitchListTile(
            title: Text(l.expirationReminders),
            subtitle: Text(s.membershipReminderDays.isEmpty
                ? l.noReminderDays
                : s.membershipReminderDays.map((d) => d == 0 ? l.onExpirationDay : l.daysBefore(d)).join(', ')),
            value: s.membershipRemindersEnabled,
            onChanged: (v) async {
              if (v) await ref.read(notificationServiceProvider).requestPermission();
              await ctrl.update((x) => x.copyWith(membershipRemindersEnabled: v));
            },
          ),
          ListTile(
            title: Text(l.reminderTime),
            trailing: Text(TimeOfDay(hour: s.reminderHour, minute: 0).format(context)),
            onTap: () async {
              final t = await showTimePicker(
                  context: context, initialTime: TimeOfDay(hour: s.reminderHour, minute: 0));
              if (t != null) await ctrl.update((x) => x.copyWith(reminderHour: t.hour));
            },
          ),
          ListTile(
            leading: const Icon(Icons.card_membership),
            title: Text(l.membershipTitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const MembershipScreen())),
          ),
          header(l.scheduleTitle),
          ListTile(
            leading: const Icon(Icons.edit_calendar),
            title: Text(l.editSchedule),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const ScheduleEditScreen())),
          ),
          header(l.dataBackup),
          ListTile(
            leading: const Icon(Icons.backup_outlined),
            title: Text(l.exportBackup),
            subtitle: Text(l.exportBackupHint),
            onTap: _busy
                ? null
                : () => _share(() => ref.read(backupServiceProvider).exportJsonFile(), l.appTitle),
          ),
          ListTile(
            leading: const Icon(Icons.restore),
            title: Text(l.importBackup),
            subtitle: Text(l.importBackupHint),
            onTap: _busy ? null : _import,
          ),
          ListTile(
            leading: const Icon(Icons.table_chart_outlined),
            title: Text(l.exportCsv),
            subtitle: Text(l.exportCsvHint),
            onTap: _busy
                ? null
                : () => _share(() => ref.read(backupServiceProvider).exportCsvFile(), l.appTitle),
          ),
          header(l.about),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(l.appTitle),
            subtitle: Text(l.versionValue(AppConstants.version)),
            onTap: () => showAboutDialog(
              context: context,
              applicationName: l.appTitle,
              applicationVersion: AppConstants.version,
              applicationIcon: const Icon(Icons.fitness_center, size: 40),
              children: [Text(l.aboutText)],
            ),
          ),
        ],
      ),
    );
  }
}
