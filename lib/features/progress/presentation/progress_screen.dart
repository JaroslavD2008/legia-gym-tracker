import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utilities/date_utils.dart';
import '../../../core/utilities/units.dart';
import '../../../shared/labels.dart';
import '../../../shared/models/workout_detail.dart';
import '../../../shared/widgets/charts.dart';
import '../../../shared/widgets/common.dart';
import '../../exercises/presentation/exercise_library_screen.dart';
import '../../settings/application/settings_controller.dart';
import '../domain/stats_calculator.dart';
import 'exercise_progress_screen.dart';

class ProgressScreen extends ConsumerStatefulWidget {
  const ProgressScreen({super.key});

  @override
  ConsumerState<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends ConsumerState<ProgressScreen> {
  StatsPeriod _period = StatsPeriod.week;
  DateTime _anchor = today();

  String _periodTitle(BuildContext context, DateRange range) {
    final l = context.l10n;
    final loc = context.localeName;
    return switch (_period) {
      StatsPeriod.day => isSameDay(_anchor, today())
          ? l.today
          : DateFormat.yMMMEd(loc).format(_anchor),
      StatsPeriod.week =>
        '${DateFormat.MMMd(loc).format(range.start)} – ${DateFormat.MMMd(loc).format(addDays(range.end, -1))}',
      StatsPeriod.month => DateFormat.yMMMM(loc).format(range.start),
      StatsPeriod.year => '${range.start.year}',
      StatsPeriod.all => l.periodAll,
    };
  }

  Future<void> _openExercise() async {
    final picked = await pickExercises(context, multi: false);
    if (picked == null || picked.isEmpty || !mounted) return;
    Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => ExerciseProgressScreen(exerciseId: picked.first.id)));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final unit = ref.watch(settingsProvider.select((s) => s.weightUnit));
    final workoutsAsync = ref.watch(completedWorkoutsProvider);
    final streak = ref.watch(streakProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l.progressTitle),
        actions: [
          IconButton(
            tooltip: l.exerciseProgress,
            icon: const Icon(Icons.query_stats),
            onPressed: _openExercise,
          ),
        ],
      ),
      body: AsyncView(
        value: workoutsAsync,
        data: (all) {
          if (all.isEmpty) {
            return EmptyState(
              icon: Icons.insights,
              title: l.noProgressTitle,
              message: l.noProgressMessage,
            );
          }
          final first = all.map((w) => w.date).reduce((a, b) => a.isBefore(b) ? a : b);
          final range = periodRange(_period, _anchor, firstWorkout: first);
          final inRange = workoutsInRange(all, range);
          final stats = overviewStats(all, range);
          final (bucketSize, buckets) = volumeBuckets(_period, range, all);
          final muscles = muscleStats(inRange);
          final loc = context.localeName;
          final canGoForward = _period != StatsPeriod.all && range.end.isBefore(addDays(today(), 1));

          String bucketLabel(ChartPoint p) => switch (bucketSize) {
                BucketSize.day => _period == StatsPeriod.week
                    ? DateFormat.E(loc).format(p.date)
                    : DateFormat.d(loc).format(p.date),
                BucketSize.month => DateFormat.MMM(loc).format(p.date),
                BucketSize.year => '${p.date.year}',
              };

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SegmentedButton<StatsPeriod>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(value: StatsPeriod.day, label: Text(l.periodDay)),
                    ButtonSegment(value: StatsPeriod.week, label: Text(l.periodWeek)),
                    ButtonSegment(value: StatsPeriod.month, label: Text(l.periodMonth)),
                    ButtonSegment(value: StatsPeriod.year, label: Text(l.periodYear)),
                    ButtonSegment(value: StatsPeriod.all, label: Text(l.periodAll)),
                  ],
                  selected: {_period},
                  onSelectionChanged: (s) => setState(() {
                    _period = s.first;
                    _anchor = today();
                  }),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  IconButton(
                    onPressed: _period == StatsPeriod.all
                        ? null
                        : () => setState(() => _anchor = shiftAnchor(_period, _anchor, -1)),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Expanded(
                    child: Text(_periodTitle(context, range),
                        textAlign: TextAlign.center, style: theme.textTheme.titleMedium),
                  ),
                  IconButton(
                    onPressed: canGoForward
                        ? () => setState(() => _anchor = shiftAnchor(_period, _anchor, 1))
                        : null,
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
              StatGrid(children: [
                StatTile(icon: Icons.fitness_center, label: l.totalWorkouts, value: '${stats.workouts}'),
                StatTile(
                    icon: Icons.scale_outlined,
                    label: l.totalVolume,
                    value: displayVolume(stats.volume, unit),
                    accent: theme.colorScheme.secondary),
                StatTile(
                    icon: Icons.check_circle_outline,
                    label: l.totalSets,
                    value: '${stats.sets}',
                    accent: context.colors.success),
                StatTile(
                    icon: Icons.repeat, label: l.totalReps, value: '${stats.reps}', accent: context.colors.info),
                StatTile(
                    icon: Icons.timer_outlined,
                    label: l.avgDuration,
                    value: stats.workouts == 0 ? '—' : formatDuration(stats.averageDuration),
                    accent: context.colors.gold),
                StatTile(
                    icon: Icons.calendar_view_week,
                    label: l.workoutsPerWeek,
                    value: formatNumber(stats.workoutsPerWeek, decimals: 1),
                    accent: theme.colorScheme.tertiary),
                if (streak != null) ...[
                  StatTile(
                      icon: Icons.local_fire_department,
                      label: l.currentStreak,
                      value: '${streak.current}',
                      accent: context.colors.gold),
                  StatTile(
                      icon: Icons.workspace_premium,
                      label: l.longestStreak,
                      value: '${streak.longest}',
                      accent: context.colors.gold),
                ],
              ]),
              SectionHeader(l.trainingVolume),
              AppCard(
                child: AppBarChart(
                  points: [
                    for (final b in buckets)
                      ChartPoint(b.start, b.value,
                          label: bucketSize == BucketSize.month
                              ? DateFormat.yMMM(loc).format(b.start)
                              : null),
                  ],
                  xLabel: bucketLabel,
                  valueLabel: (v) => displayVolume(v, unit),
                ),
              ),
              SectionHeader(l.weeklyFrequency),
              AppCard(
                child: AppBarChart(
                  color: theme.colorScheme.secondary,
                  points: [
                    for (final b in weeklyFrequency(all, DateTime.now()))
                      ChartPoint(b.start, b.value,
                          label: l.weekOf(DateFormat.MMMd(loc).format(b.start))),
                  ],
                  xLabel: (p) => DateFormat.Md(loc).format(p.date),
                  valueLabel: (v) => formatNumber(v, decimals: 0),
                  labelEvery: 3,
                ),
              ),
              SectionHeader(l.monthlyActivity),
              AppCard(
                child: AppBarChart(
                  color: context.colors.gold,
                  points: [
                    for (final b in monthlyActivity(all, DateTime.now()))
                      ChartPoint(b.start, b.count.toDouble(),
                          label: DateFormat.yMMM(loc).format(b.start)),
                  ],
                  xLabel: (p) => DateFormat.MMM(loc).format(p.date).substring(0, 1),
                  valueLabel: (v) => formatNumber(v, decimals: 0),
                  labelEvery: 1,
                ),
              ),
              SectionHeader(l.muscleGroups),
              if (muscles.isEmpty)
                AppCard(child: Text(l.noDataForPeriod))
              else
                AppCard(
                  child: Column(
                    children: [
                      for (final m in muscles)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 92,
                                child: Text(muscleLabel(l, m.muscle),
                                    style: theme.textTheme.bodyMedium
                                        ?.copyWith(fontWeight: FontWeight.w700)),
                              ),
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: LinearProgressIndicator(
                                    value: m.sets / muscles.first.sets,
                                    minHeight: 10,
                                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              SizedBox(
                                width: 86,
                                child: Text(l.setsAndDays(m.sets, m.workouts),
                                    textAlign: TextAlign.right,
                                    style: theme.textTheme.bodySmall
                                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              SectionHeader(l.exerciseProgress, action: l.chooseExercise, onAction: _openExercise),
              ..._topExercises(context, inRange.isEmpty ? all : inRange),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _topExercises(BuildContext context, List<WorkoutDetail> workouts) {
    final counts = <int, (String, int)>{};
    for (final w in workouts) {
      for (final e in w.exercises) {
        if (e.completedSets.isEmpty) continue;
        final c = counts[e.exercise.id];
        counts[e.exercise.id] = (e.exercise.name, (c?.$2 ?? 0) + 1);
      }
    }
    final list = counts.entries.toList()..sort((a, b) => b.value.$2.compareTo(a.value.$2));
    return [
      for (final e in list.take(6))
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            tileColor: Theme.of(context).colorScheme.surfaceContainer,
            title: Text(e.value.$1, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(context.l10n.sessionsCount(e.value.$2)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => ExerciseProgressScreen(exerciseId: e.key))),
          ),
        ),
    ];
  }
}
