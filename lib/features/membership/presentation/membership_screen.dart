import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utilities/date_utils.dart';
import '../../../shared/labels.dart';
import '../../../shared/widgets/common.dart';
import '../../settings/application/settings_controller.dart';
import '../application/membership_reminders.dart';
import '../data/membership_repository.dart';

const reminderDayOptions = [30, 14, 7, 3, 2, 1, 0];

class MembershipScreen extends ConsumerWidget {
  const MembershipScreen({super.key});

  Future<void> _afterChange(WidgetRef ref) async {
    final n = ref.read(notificationServiceProvider);
    if (ref.read(settingsProvider).membershipRemindersEnabled) await n.requestPermission();
    await ref.read(membershipRemindersProvider).sync();
  }

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final result = await showModalBottomSheet<(DateTime, DateTime, String?)>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _PeriodForm(
        title: context.l10n.addMembership,
        start: today(),
        expiration: DateTime(today().year, today().month + 1, today().day),
      ),
    );
    if (result == null) return;
    await ref
        .read(membershipRepositoryProvider)
        .add(start: result.$1, expiration: result.$2, note: result.$3);
    await _afterChange(ref);
  }

  Future<void> _renew(BuildContext context, WidgetRef ref, Membership current) async {
    final l = context.l10n;
    final base = current.expirationDate.isBefore(today()) ? today() : current.expirationDate;
    final picked = await showDatePicker(
      context: context,
      helpText: l.newExpirationDate,
      initialDate: DateTime(base.year, base.month + 1, base.day),
      firstDate: addDays(current.expirationDate, 1),
      lastDate: DateTime(today().year + 10),
    );
    if (picked == null) return;
    try {
      await ref.read(membershipRepositoryProvider).renew(newExpiration: picked);
      await _afterChange(ref);
      if (context.mounted) showSnack(context, l.membershipRenewed(fmtDate(context, picked)));
    } on ArgumentError catch (e) {
      if (context.mounted) showSnack(context, '${e.message}');
    }
  }

  Future<void> _edit(BuildContext context, WidgetRef ref, Membership m) async {
    final result = await showModalBottomSheet<(DateTime, DateTime, String?)>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _PeriodForm(
        title: context.l10n.editMembership,
        start: m.startDate,
        expiration: m.expirationDate,
        note: m.note,
      ),
    );
    if (result == null) return;
    await ref
        .read(membershipRepositoryProvider)
        .update(m.id, start: result.$1, expiration: result.$2, note: result.$3);
    await _afterChange(ref);
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, Membership m) async {
    final l = context.l10n;
    final ok = await confirmDialog(context,
        title: l.deletePeriodTitle,
        message: l.deletePeriodMessage,
        confirmLabel: l.delete,
        destructive: true);
    if (!ok) return;
    await ref.read(membershipRepositoryProvider).delete(m.id);
    await _afterChange(ref);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final all = ref.watch(membershipsProvider);
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l.membershipTitle)),
      body: AsyncView(
        value: all,
        data: (list) {
          final status = membershipStatus(list, DateTime.now());
          final current = status.current;
          if (current == null) {
            return EmptyState(
              icon: Icons.card_membership,
              title: l.noMembershipTitle,
              message: l.noMembershipMessage,
              actionLabel: l.addMembership,
              onAction: () => _add(context, ref),
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            children: [
              MembershipCard(status: status),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _renew(context, ref, current),
                      icon: const Icon(Icons.autorenew),
                      label: Text(l.renewMembership),
                    ),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(minimumSize: const Size(0, 52)),
                    onPressed: () => _edit(context, ref, current),
                    icon: const Icon(Icons.edit_outlined),
                    label: Text(l.edit),
                  ),
                ],
              ),
              SectionHeader(l.reminders),
              AppCard(
                padding: const EdgeInsets.fromLTRB(16, 4, 8, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l.expirationReminders),
                      subtitle: Text(l.remindAt(TimeOfDay(hour: settings.reminderHour, minute: 0).format(context))),
                      value: settings.membershipRemindersEnabled,
                      onChanged: (v) async {
                        if (v) await ref.read(notificationServiceProvider).requestPermission();
                        await ref
                            .read(settingsProvider.notifier)
                            .update((s) => s.copyWith(membershipRemindersEnabled: v));
                      },
                    ),
                    if (settings.membershipRemindersEnabled)
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final d in reminderDayOptions)
                            FilterChip(
                              label: Text(d == 0 ? l.onExpirationDay : l.daysBefore(d)),
                              selected: settings.membershipReminderDays.contains(d),
                              onSelected: (sel) {
                                final days = {...settings.membershipReminderDays};
                                sel ? days.add(d) : days.remove(d);
                                ref.read(settingsProvider.notifier).update((s) => s.copyWith(
                                    membershipReminderDays: days.toList()..sort((a, b) => b.compareTo(a))));
                              },
                            ),
                        ],
                      ),
                  ],
                ),
              ),
              SectionHeader(l.membershipHistory),
              for (final m in list)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: AppCard(
                    padding: const EdgeInsets.fromLTRB(16, 10, 4, 10),
                    child: Row(
                      children: [
                        Icon(m.id == current.id ? Icons.verified : Icons.history,
                            color: m.id == current.id ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${fmtDate(context, m.startDate)} – ${fmtDate(context, m.expirationDate)}',
                                  style: theme.textTheme.titleSmall),
                              Text(
                                [
                                  l.daysCount(daysBetween(m.startDate, m.expirationDate) + 1),
                                  if (m.id == current.id) l.current,
                                  if (m.note != null) m.note!,
                                ].join(' · '),
                                style: theme.textTheme.bodySmall
                                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                        PopupMenuButton<String>(
                          onSelected: (a) =>
                              a == 'edit' ? _edit(context, ref, m) : _delete(context, ref, m),
                          itemBuilder: (_) => [
                            PopupMenuItem(value: 'edit', child: Text(l.edit)),
                            PopupMenuItem(value: 'delete', child: Text(l.delete)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Countdown card, also used on the dashboard.
class MembershipCard extends StatelessWidget {
  const MembershipCard({super.key, required this.status, this.onTap, this.compact = false});
  final MembershipStatus status;
  final VoidCallback? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final colors = context.colors;
    final current = status.current;
    final days = status.daysRemaining ?? 0;
    final (color, label) = switch (status.state) {
      MembershipState.none => (colors.muted, l.membershipNone),
      MembershipState.active => (colors.success, l.membershipActive),
      MembershipState.expiringSoon => (colors.gold, l.membershipExpiringSoon),
      MembershipState.expiresToday => (colors.gold, l.membershipExpiresToday),
      MembershipState.expired => (colors.danger, l.membershipExpired),
    };
    if (current == null) {
      return AppCard(
        onTap: onTap,
        child: Row(children: [
          Icon(Icons.card_membership, color: colors.muted),
          const SizedBox(width: 12),
          Expanded(child: Text(l.noMembershipShort)),
          const Icon(Icons.chevron_right),
        ]),
      );
    }
    return AppCard(
      onTap: onTap,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [color.withValues(alpha: 0.22), theme.colorScheme.surfaceContainer],
      ),
      borderColor: color.withValues(alpha: 0.4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.card_membership, color: color),
            const SizedBox(width: 8),
            Expanded(child: Text(l.legiaMembership, style: theme.textTheme.titleSmall)),
            Pill(label, color: color),
          ]),
          SizedBox(height: compact ? 10 : 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(days < 0 ? '${-days}' : '$days',
                  style: (compact ? theme.textTheme.headlineMedium : theme.textTheme.displaySmall)
                      ?.copyWith(color: color, fontWeight: FontWeight.w900)),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  days < 0 ? l.daysAgoExpired(-days) : l.daysRemaining(days),
                  style: theme.textTheme.titleSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: status.progress,
              minHeight: 8,
              color: color,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
            ),
          ),
          const SizedBox(height: 8),
          Text(l.expiresOn(fmtWeekdayDate(context, current.expirationDate)),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}

class _PeriodForm extends StatefulWidget {
  const _PeriodForm({required this.title, required this.start, required this.expiration, this.note});
  final String title;
  final DateTime start;
  final DateTime expiration;
  final String? note;

  @override
  State<_PeriodForm> createState() => _PeriodFormState();
}

class _PeriodFormState extends State<_PeriodForm> {
  late DateTime _start = widget.start;
  late DateTime _expiration = widget.expiration;
  late final _note = TextEditingController(text: widget.note);
  String? _error;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _pick(bool start) async {
    final d = await showDatePicker(
      context: context,
      initialDate: start ? _start : _expiration,
      firstDate: DateTime(2000),
      lastDate: DateTime(today().year + 10),
    );
    if (d == null) return;
    setState(() {
      start ? _start = d : _expiration = d;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(widget.title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              ListTile(
                tileColor: Theme.of(context).colorScheme.surfaceContainerHigh,
                leading: const Icon(Icons.play_circle_outline),
                title: Text(l.startDate),
                trailing: Text(fmtDate(context, _start)),
                onTap: () => _pick(true),
              ),
              const SizedBox(height: 8),
              ListTile(
                tileColor: Theme.of(context).colorScheme.surfaceContainerHigh,
                leading: const Icon(Icons.event_busy),
                title: Text(l.expirationDate),
                trailing: Text(fmtDate(context, _expiration)),
                onTap: () => _pick(false),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _note,
                maxLength: 100,
                decoration: InputDecoration(labelText: l.noteOptional, errorText: _error),
              ),
              FilledButton(
                onPressed: () {
                  if (dateOnly(_expiration).isBefore(dateOnly(_start))) {
                    setState(() => _error = l.expirationBeforeStart);
                    return;
                  }
                  Navigator.pop(context, (_start, _expiration, _note.text));
                },
                child: Text(l.save),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
