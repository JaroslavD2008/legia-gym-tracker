import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/home_shell.dart';
import '../../../core/constants/enums.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utilities/date_utils.dart';
import '../../../core/utilities/units.dart';
import '../../../shared/labels.dart';
import '../../../shared/widgets/common.dart';
import '../../history/presentation/history_screen.dart';
import '../../membership/presentation/membership_screen.dart';
import '../../personal_records/presentation/records_screen.dart';
import '../../progress/domain/stats_calculator.dart';
import '../../schedule/domain/streak_calculator.dart';
import '../../schedule/presentation/schedule_screen.dart';
import '../../settings/application/settings_controller.dart';
import '../../templates/data/template_repository.dart';
import '../../workouts/application/workout_launcher.dart';
import '../../workouts/presentation/active_workout_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  String _greeting(BuildContext context) {
    final l = context.l10n;
    final h = DateTime.now().hour;
    if (h < 12) return l.goodMorning;
    if (h < 18) return l.goodAfternoon;
    return l.goodEvening;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final colors = context.colors;
    final unit = ref.watch(settingsProvider.select((s) => s.weightUnit));
    final workoutsAsync = ref.watch(completedWorkoutsProvider);
    final workouts = workoutsAsync.value ?? const [];
    final templates = ref.watch(templatesProvider).value ?? const <TemplateDetail>[];
    final streak = ref.watch(streakProvider);
    final resolver = ref.watch(scheduleResolverProvider);
    final membership = ref.watch(membershipStatusProvider);
    final active = ref.watch(activeWorkoutProvider).value;
    final records = ref.watch(recordsProvider).value ?? const <PersonalRecord>[];

    final now = DateTime.now();
    final weekRange = DateRange(startOfWeek(now), addDays(startOfWeek(now), 7));
    final week = overviewStats(workouts, weekRange);

    // Today's / next scheduled workout. Today is skipped once trained.
    final trainedToday = streak?.completedDays.contains(today()) ?? false;
    final next = nextScheduledDay(resolver, now, skipDays: trainedToday ? {today()} : const {});
    TemplateDetail? nextTemplate;
    if (next != null && next.$2.templateId != null) {
      nextTemplate = templates.where((t) => t.id == next.$2.templateId).firstOrNull;
    }
    final isTodayNext = next != null && next.$1 == today();

    final exerciseNames = {
      for (final w in workouts)
        for (final e in w.exercises) e.exercise.id: e.exercise.name,
    };
    final recentPrs = records
        .where((r) =>
            r.previousValue != null &&
            (r.type == RecordType.estimatedOneRepMax || r.type == RecordType.maxWeight))
        .take(4)
        .toList();

    void quickStart() {
      if (active != null) {
        Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => ActiveWorkoutScreen(workoutId: active.id)));
      } else if (isTodayNext && nextTemplate != null) {
        startWorkout(context, ref, template: nextTemplate);
      } else {
        showStartWorkoutSheet(context, ref);
      }
    }

    return Scaffold(
      body: SafeArea(
        child: workoutsAsync.hasError
            ? ErrorView(error: workoutsAsync.error!)
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                children: [
                  Text(fmtWeekdayDate(context, now).toUpperCase(),
                      style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant, letterSpacing: 1.2)),
                  const SizedBox(height: 2),
                  Text(_greeting(context), style: theme.textTheme.headlineMedium),
                  const SizedBox(height: 16),
                  _QuickStartCard(
                    title: active != null
                        ? l.resumeWorkout
                        : (isTodayNext && nextTemplate != null)
                            ? l.startNamed(nextTemplate.template.name)
                            : l.quickStart,
                    subtitle: active != null
                        ? active.name
                        : (isTodayNext && nextTemplate != null)
                            ? l.scheduledForToday
                            : l.quickStartHint,
                    onTap: quickStart,
                  ),
                  const SizedBox(height: 12),
                  StatGrid(children: [
                    StatTile(
                      icon: Icons.local_fire_department,
                      label: l.currentStreak,
                      value: '${streak?.current ?? 0}',
                      accent: colors.gold,
                      onTap: () => Navigator.of(context)
                          .push(MaterialPageRoute(builder: (_) => const ScheduleScreen())),
                    ),
                    StatTile(
                      icon: Icons.workspace_premium,
                      label: l.longestStreak,
                      value: '${streak?.longest ?? 0}',
                      accent: colors.gold,
                    ),
                    StatTile(
                      icon: Icons.calendar_view_week,
                      label: l.workoutsThisWeek,
                      value: '${week.workouts}',
                      accent: theme.colorScheme.primary,
                    ),
                    StatTile(
                      icon: Icons.scale_outlined,
                      label: l.volumeThisWeek,
                      value: displayVolume(week.volume, unit),
                      accent: theme.colorScheme.secondary,
                    ),
                  ]),
                  SectionHeader(l.nextWorkout,
                      action: l.schedule,
                      onAction: () => Navigator.of(context)
                          .push(MaterialPageRoute(builder: (_) => const ScheduleScreen()))),
                  AppCard(
                    onTap: () => Navigator.of(context)
                        .push(MaterialPageRoute(builder: (_) => const ScheduleScreen())),
                    child: next == null
                        ? Row(children: [
                            Icon(Icons.event_repeat, color: theme.colorScheme.primary),
                            const SizedBox(width: 12),
                            Expanded(child: Text(l.noScheduleShort)),
                            const Icon(Icons.chevron_right),
                          ])
                        : Row(children: [
                            Container(
                              width: 52,
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Column(children: [
                                Text(weekdayShort(context, next.$1.weekday).toUpperCase(),
                                    style: theme.textTheme.labelSmall
                                        ?.copyWith(color: theme.colorScheme.primary)),
                                Text('${next.$1.day}',
                                    style: theme.textTheme.titleLarge
                                        ?.copyWith(color: theme.colorScheme.primary)),
                              ]),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(nextTemplate?.template.name ?? l.trainingDay,
                                      style: theme.textTheme.titleMedium),
                                  Text(
                                    isTodayNext
                                        ? l.today
                                        : next.$1 == addDays(today(), 1)
                                            ? l.tomorrow
                                            : l.inDays(daysBetween(today(), next.$1)),
                                    style: theme.textTheme.bodySmall
                                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                                  ),
                                ],
                              ),
                            ),
                            if (nextTemplate != null && active == null)
                              IconButton.filledTonal(
                                tooltip: l.startWorkout,
                                onPressed: () => startWorkout(context, ref, template: nextTemplate),
                                icon: const Icon(Icons.play_arrow_rounded),
                              ),
                          ]),
                  ),
                  SectionHeader(l.membershipTitle),
                  if (membership != null)
                    MembershipCard(
                      status: membership,
                      compact: true,
                      onTap: () => Navigator.of(context)
                          .push(MaterialPageRoute(builder: (_) => const MembershipScreen())),
                    ),
                  SectionHeader(l.recentWorkouts,
                      action: workouts.isEmpty ? null : l.seeAll,
                      onAction: () => HomeShell.tabIndex.value = 2),
                  if (workouts.isEmpty)
                    AppCard(
                      child: EmptyState(
                        compact: true,
                        icon: Icons.fitness_center,
                        title: l.welcomeTitle,
                        message: templates.isEmpty ? l.welcomeNoTemplates : l.welcomeMessage,
                        actionLabel: templates.isEmpty ? l.createTemplate : null,
                        onAction: () => HomeShell.tabIndex.value = 1,
                      ),
                    )
                  else
                    for (final w in workouts.take(3))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: WorkoutHistoryTile(workout: w),
                      ),
                  SectionHeader(l.personalRecords,
                      action: records.isEmpty ? null : l.seeAll,
                      onAction: () => Navigator.of(context)
                          .push(MaterialPageRoute(builder: (_) => const RecordsScreen()))),
                  if (recentPrs.isEmpty)
                    AppCard(
                      child: Row(children: [
                        Icon(Icons.military_tech, color: colors.gold),
                        const SizedBox(width: 12),
                        Expanded(child: Text(l.noRecordsShort)),
                      ]),
                    )
                  else
                    AppCard(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Column(
                        children: [
                          for (final r in recentPrs)
                            ListTile(
                              leading: Icon(Icons.military_tech, color: colors.gold),
                              title: Text(exerciseNames[r.exerciseId] ?? '—',
                                  style: const TextStyle(fontWeight: FontWeight.w700)),
                              subtitle: Text(
                                  '${recordTypeLabel(l, r.type)} · ${fmtDateShort(context, r.achievedAt)}'),
                              trailing: Text(displayWeightWithUnit(r.value, unit),
                                  style: theme.textTheme.titleSmall?.copyWith(color: colors.gold)),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

class _QuickStartCard extends StatelessWidget {
  const _QuickStartCard({required this.title, required this.subtitle, required this.onTap});
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme.primary;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(20),
      borderColor: c.withValues(alpha: 0.5),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [c.withValues(alpha: 0.30), c.withValues(alpha: 0.06)],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.headlineSmall),
                const SizedBox(height: 4),
                Text(subtitle,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: c,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: c.withValues(alpha: 0.45), blurRadius: 18)],
            ),
            child: Icon(Icons.play_arrow_rounded, size: 36, color: theme.colorScheme.onPrimary),
          ),
        ],
      ),
    );
  }
}
