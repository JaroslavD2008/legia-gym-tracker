import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utilities/date_utils.dart';
import '../../../core/utilities/units.dart';
import '../../../shared/labels.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/month_calendar.dart';
import '../../progress/domain/stats_calculator.dart';
import '../data/schedule_repository.dart';
import '../domain/streak_calculator.dart';

class ScheduleScreen extends ConsumerStatefulWidget {
  const ScheduleScreen({super.key});

  @override
  ConsumerState<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends ConsumerState<ScheduleScreen> {
  DateTime _month = startOfMonth(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final colors = context.colors;
    final resolver = ref.watch(scheduleResolverProvider);
    final streak = ref.watch(streakProvider);
    final templates = ref.watch(templatesProvider).value ?? const [];
    final workouts = ref.watch(completedWorkoutsProvider).value ?? const [];
    final names = {for (final t in templates) t.id: t.template.name};
    final week = resolver.weekPlan(DateTime.now());
    final now = DateTime.now();

    if (streak == null) {
      return Scaffold(appBar: AppBar(title: Text(l.scheduleTitle)), body: const Center(child: CircularProgressIndicator()));
    }

    final monthRange = DateRange(startOfMonth(_month), DateTime(_month.year, _month.month + 1));
    final weekRange = DateRange(startOfWeek(now), addDays(startOfWeek(now), 7));
    final monthStats = consistency(monthRange, streak, resolver);
    final weekStats = consistency(weekRange, streak, resolver, includeFuture: true);
    final weekDone = weekStats.completed;
    final weekPlanned = weekStats.scheduled;
    final last4 = overviewStats(workouts, DateRange(addDays(today(), -27), addDays(today(), 1)));

    return Scaffold(
      appBar: AppBar(
        title: Text(l.scheduleTitle),
        actions: [
          IconButton(
            tooltip: l.editSchedule,
            icon: const Icon(Icons.edit_calendar),
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const ScheduleEditScreen())),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          StatGrid(children: [
            StatTile(
                icon: Icons.local_fire_department,
                label: l.currentStreak,
                value: '${streak.current}',
                accent: colors.gold),
            StatTile(
                icon: Icons.workspace_premium,
                label: l.longestStreak,
                value: '${streak.longest}',
                accent: colors.gold),
            StatTile(
                icon: Icons.donut_large,
                label: l.weeklyCompletion,
                value: weekPlanned == 0 ? '—' : '${weekStats.percent}%',
                caption: weekPlanned == 0 ? null : l.ofPlanned(weekDone, weekPlanned),
                accent: colors.success),
            StatTile(
                icon: Icons.calendar_month,
                label: l.monthlyConsistency,
                value: monthStats.scheduled == 0 ? '—' : '${monthStats.percent}%',
                caption: monthStats.scheduled == 0 ? null : l.ofPlanned(monthStats.completed, monthStats.scheduled),
                accent: theme.colorScheme.secondary),
            StatTile(
                icon: Icons.fitness_center, label: l.totalCompleted, value: '${workouts.length}'),
            StatTile(
                icon: Icons.speed,
                label: l.trainingFrequency,
                value: l.perWeek(formatNumber(last4.workoutsPerWeek, decimals: 1)),
                caption: l.last4Weeks,
                accent: colors.info),
          ]),
          SectionHeader(l.weeklyPlan, action: l.edit, onAction: () {
            Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ScheduleEditScreen()));
          }),
          if (resolver.isEmpty)
            EmptyState(
              compact: true,
              icon: Icons.event_repeat,
              title: l.noScheduleTitle,
              message: l.noScheduleMessage,
              actionLabel: l.setUpSchedule,
              onAction: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const ScheduleEditScreen())),
            )
          else
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                children: [
                  for (var d = 1; d <= 7; d++)
                    ListTile(
                      dense: true,
                      leading: CircleAvatar(
                        radius: 16,
                        backgroundColor: week[d]!.isTraining
                            ? theme.colorScheme.primary.withValues(alpha: 0.18)
                            : theme.colorScheme.surfaceContainerHighest,
                        child: Text(weekdayShort(context, d).substring(0, 1),
                            style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: week[d]!.isTraining
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.onSurfaceVariant)),
                      ),
                      title: Text(weekdayLong(context, d),
                          style: TextStyle(fontWeight: d == now.weekday ? FontWeight.w800 : FontWeight.w500)),
                      trailing: Text(
                        week[d]!.isTraining
                            ? (names[week[d]!.templateId] ?? l.trainingDay)
                            : l.restDay,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: week[d]!.isTraining
                              ? theme.colorScheme.onSurface
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          SectionHeader(l.calendar),
          AppCard(
            child: Column(
              children: [
                MonthCalendar(
                  month: _month,
                  onMonthChanged: (m) => setState(() => _month = m),
                  styleFor: (d) => switch (statusForDay(d, streak, resolver)) {
                    DayStatus.completed => CalendarDayStyle(
                        fill: colors.success.withValues(alpha: 0.25), dot: colors.success),
                    DayStatus.missed => CalendarDayStyle(
                        fill: colors.danger.withValues(alpha: 0.18), dot: colors.danger),
                    DayStatus.pending => CalendarDayStyle(border: colors.gold),
                    DayStatus.upcoming => CalendarDayStyle(
                        border: theme.colorScheme.outline, dot: theme.colorScheme.outline),
                    DayStatus.rest => CalendarDayStyle(textColor: theme.colorScheme.onSurfaceVariant),
                  },
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 14,
                  runSpacing: 6,
                  children: [
                    _Legend(color: colors.success, label: l.legendCompleted),
                    _Legend(color: colors.danger, label: l.legendMissed),
                    _Legend(color: colors.gold, label: l.legendToday),
                    _Legend(color: theme.colorScheme.outline, label: l.legendPlanned),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(l.streakRulesExplanation,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ]);
}

class ScheduleEditScreen extends ConsumerStatefulWidget {
  const ScheduleEditScreen({super.key});

  @override
  ConsumerState<ScheduleEditScreen> createState() => _ScheduleEditScreenState();
}

class _ScheduleEditScreenState extends ConsumerState<ScheduleEditScreen> {
  late final Map<int, bool> _training;
  late final Map<int, int?> _template;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final week = ref.read(scheduleResolverProvider).weekPlan(DateTime.now());
    _training = {for (var d = 1; d <= 7; d++) d: week[d]!.isTraining};
    _template = {for (var d = 1; d <= 7; d++) d: week[d]!.templateId};
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    await ref.read(scheduleRepositoryProvider).saveWeek([
      for (var d = 1; d <= 7; d++)
        ScheduleDayInput(weekday: d, isTraining: _training[d]!, templateId: _template[d]),
    ]);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final templates = ref.watch(templatesProvider).value ?? const [];
    final validIds = templates.map((t) => t.id).toSet();
    return Scaffold(
      appBar: AppBar(title: Text(l.editSchedule)),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(onPressed: _saving ? null : _save, child: Text(l.save)),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l.scheduleEditHint,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          const SizedBox(height: 12),
          for (var d = 1; d <= 7; d++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(weekdayLong(context, d), style: theme.textTheme.titleMedium)),
                        Text(_training[d]! ? l.trainingDay : l.restDay,
                            style: theme.textTheme.bodySmall),
                        Switch(
                          value: _training[d]!,
                          onChanged: (v) => setState(() => _training[d] = v),
                        ),
                      ],
                    ),
                    if (_training[d]!)
                      DropdownButtonFormField<int?>(
                        initialValue: validIds.contains(_template[d]) ? _template[d] : null,
                        decoration: InputDecoration(labelText: l.workoutTemplate, isDense: true),
                        items: [
                          DropdownMenuItem(value: null, child: Text(l.anyWorkout)),
                          for (final t in templates)
                            DropdownMenuItem(value: t.id, child: Text(t.template.name)),
                        ],
                        onChanged: (v) => setState(() => _template[d] = v),
                      ),
                    if (_training[d]!) const SizedBox(height: 6),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
