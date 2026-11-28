import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/enums.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utilities/units.dart';
import '../../../shared/labels.dart';
import '../../../shared/widgets/common.dart';
import '../../progress/presentation/exercise_progress_screen.dart';
import '../../settings/application/settings_controller.dart';
import '../../workouts/presentation/workout_summary_screen.dart';
import '../domain/achievements.dart';
import 'goal_edit_sheet.dart';

class RecordsScreen extends ConsumerWidget {
  const RecordsScreen({super.key, this.initialTab = 0});
  final int initialTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return DefaultTabController(
      length: 3,
      initialIndex: initialTab,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.recordsAndGoals),
          bottom: TabBar(tabs: [
            Tab(text: l.records),
            Tab(text: l.goals),
            Tab(text: l.achievements),
          ]),
        ),
        body: const TabBarView(children: [_RecordsTab(), _GoalsTab(), _AchievementsTab()]),
      ),
    );
  }
}

class _RecordsTab extends ConsumerWidget {
  const _RecordsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final unit = ref.watch(settingsProvider.select((s) => s.weightUnit));
    final records = ref.watch(recordsProvider);
    final exercises = {
      for (final w in ref.watch(completedWorkoutsProvider).value ?? const [])
        for (final e in w.exercises) e.exercise.id: e.exercise,
    };
    return AsyncView(
      value: records,
      data: (all) {
        if (all.isEmpty) {
          return EmptyState(
              icon: Icons.military_tech, title: l.noRecordsTitle, message: l.noRecordsMessage);
        }
        // Current best per exercise and type, plus how many times improved.
        final best = <int, Map<RecordType, PersonalRecord>>{};
        final latest = <int, DateTime>{};
        for (final r in all) {
          final m = best[r.exerciseId] ??= {};
          final cur = m[r.type];
          if (cur == null || r.value > cur.value) m[r.type] = r;
          final d = latest[r.exerciseId];
          if (d == null || r.achievedAt.isAfter(d)) latest[r.exerciseId] = r.achievedAt;
        }
        final ids = best.keys.toList()..sort((a, b) => latest[b]!.compareTo(latest[a]!));
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: ids.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final id = ids[i];
            final ex = exercises[id];
            final m = best[id]!;
            final strength = m[RecordType.estimatedOneRepMax];
            final heavy = m[RecordType.maxWeight];
            final reps = m[RecordType.maxReps];
            final history = all
                .where((r) => r.exerciseId == id && r.type == RecordType.estimatedOneRepMax)
                .toList();
            return AppCard(
              onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => ExerciseProgressScreen(exerciseId: id))),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Expanded(child: Text(ex?.name ?? '—', style: theme.textTheme.titleMedium)),
                    Text(fmtDateShort(context, latest[id]!),
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                  ]),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      if (heavy != null)
                        Expanded(
                          child: _RecordValue(
                            label: l.recordMaxWeight,
                            value: displayWeightWithUnit(heavy.value, unit),
                            detail: '× ${heavy.reps}',
                          ),
                        ),
                      if (strength != null)
                        Expanded(
                          child: _RecordValue(
                            label: l.recordE1rm,
                            value: displayWeightWithUnit(strength.value, unit),
                            detail: '${displayWeight(strength.weight, unit)} × ${strength.reps}',
                            color: context.colors.gold,
                          ),
                        ),
                      if (heavy == null && reps != null)
                        Expanded(
                          child: _RecordValue(
                            label: l.recordMaxReps,
                            value: recordValueText(RecordType.maxReps, reps.value, unit),
                            detail: fmtDateShort(context, reps.achievedAt),
                          ),
                        ),
                    ],
                  ),
                  if (history.length > 1) ...[
                    const SizedBox(height: 10),
                    Text(l.previousRecords, style: theme.textTheme.labelMedium),
                    const SizedBox(height: 4),
                    for (final r in history.reversed.skip(1).take(3))
                      Text(
                        '${fmtDate(context, r.achievedAt)} · ${displayWeightWithUnit(r.value, unit)} '
                        '(${displayWeight(r.weight, unit)} × ${r.reps})',
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _RecordValue extends StatelessWidget {
  const _RecordValue({required this.label, required this.value, required this.detail, this.color});
  final String label;
  final String value;
  final String detail;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        Text(value,
            style: theme.textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w800, color: color)),
        Text(detail, style: theme.textTheme.bodySmall),
      ],
    );
  }
}

class _GoalsTab extends ConsumerWidget {
  const _GoalsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final goals = ref.watch(goalsProvider);
    final records = ref.watch(recordsProvider).value ?? const <PersonalRecord>[];
    final names = {
      for (final e in ref.watch(exercisesProvider).value ?? const <Exercise>[]) e.id: e.name,
    };
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_goal',
        onPressed: () => showGoalEditSheet(context),
        icon: const Icon(Icons.flag),
        label: Text(l.addGoal),
      ),
      body: AsyncView(
        value: goals,
        data: (list) {
          if (list.isEmpty) {
            return EmptyState(
              icon: Icons.flag_outlined,
              title: l.noGoalsTitle,
              message: l.noGoalsMessage,
              actionLabel: l.addGoal,
              onAction: () => showGoalEditSheet(context),
            );
          }
          final sorted = [...list]..sort((a, b) {
              if ((a.achievedAt == null) != (b.achievedAt == null)) {
                return a.achievedAt == null ? -1 : 1;
              }
              return b.createdAt.compareTo(a.createdAt);
            });
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            itemCount: sorted.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (_, i) => GoalTile(
              goal: sorted[i],
              exerciseName: names[sorted[i].exerciseId] ?? '—',
              records: records,
            ),
          );
        },
      ),
    );
  }
}

class _AchievementsTab extends ConsumerWidget {
  const _AchievementsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final unit = ref.watch(settingsProvider.select((s) => s.weightUnit));
    final workouts = ref.watch(completedWorkoutsProvider).value ?? const [];
    final records = ref.watch(recordsProvider).value ?? const <PersonalRecord>[];
    final streak = ref.watch(streakProvider);
    final list = computeAchievements(
        workouts: workouts, longestStreak: streak?.longest ?? 0, records: records);
    final unlocked = list.where((a) => a.unlocked).length;

    String title(Achievement a) => switch (a.kind) {
          AchievementKind.workouts => l.achWorkouts(a.threshold.toInt()),
          AchievementKind.streak => l.achStreak(a.threshold.toInt()),
          AchievementKind.volume => l.achVolume(displayVolume(a.threshold, unit)),
          AchievementKind.records => l.achRecords(a.threshold.toInt()),
        };
    IconData icon(Achievement a) => switch (a.kind) {
          AchievementKind.workouts => Icons.fitness_center,
          AchievementKind.streak => Icons.local_fire_department,
          AchievementKind.volume => Icons.scale,
          AchievementKind.records => Icons.military_tech,
        };

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(l.achievementsUnlocked(unlocked, list.length), style: theme.textTheme.titleMedium),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 180, mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 0.95),
          itemCount: list.length,
          itemBuilder: (_, i) {
            final a = list[i];
            final c = a.unlocked ? context.colors.gold : theme.colorScheme.onSurfaceVariant;
            return AppCard(
              borderColor: a.unlocked ? context.colors.gold.withValues(alpha: 0.5) : null,
              padding: const EdgeInsets.all(12),
              child: Opacity(
                opacity: a.unlocked ? 1 : 0.6,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(a.unlocked ? icon(a) : Icons.lock_outline, color: c, size: 32),
                    const SizedBox(height: 8),
                    Text(title(a),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        style: theme.textTheme.labelLarge),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: a.ratio,
                        minHeight: 5,
                        color: c,
                        backgroundColor: theme.colorScheme.surfaceContainerHighest,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
