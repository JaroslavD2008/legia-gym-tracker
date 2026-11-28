import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/enums.dart';
import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utilities/date_utils.dart';
import '../../../core/utilities/units.dart';
import '../../../shared/labels.dart';
import '../../../shared/models/workout_detail.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/month_calendar.dart';
import '../../settings/application/settings_controller.dart';
import 'workout_detail_screen.dart';

/// Filter value for workouts with no template (deleted or empty workouts).
const _noTemplate = -1;

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  bool _calendar = false;
  int? _templateFilter;
  DateTimeRange? _dateFilter;
  DateTime _month = startOfMonth(DateTime.now());
  DateTime? _selectedDay;

  List<WorkoutDetail> _apply(List<WorkoutDetail> all) => all.where((w) {
        if (_templateFilter != null) {
          if (_templateFilter == _noTemplate) {
            if (w.workout.templateId != null) return false;
          } else if (w.workout.templateId != _templateFilter) {
            return false;
          }
        }
        if (_dateFilter != null) {
          final r = DateRange(dateOnly(_dateFilter!.start), addDays(dateOnly(_dateFilter!.end), 1));
          if (!r.contains(w.date)) return false;
        }
        return true;
      }).toList();

  Future<void> _pickDates() async {
    final r = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      initialDateRange: _dateFilter,
    );
    if (r != null) setState(() => _dateFilter = r);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final workouts = ref.watch(completedWorkoutsProvider);
    final templates = ref.watch(templatesProvider).value ?? const [];

    return Scaffold(
      appBar: AppBar(
        title: Text(l.historyTitle),
        actions: [
          IconButton(
            tooltip: _calendar ? l.listView : l.calendarView,
            icon: Icon(_calendar ? Icons.view_list : Icons.calendar_month),
            onPressed: () => setState(() => _calendar = !_calendar),
          ),
        ],
      ),
      body: AsyncView(
        value: workouts,
        data: (all) {
          if (all.isEmpty) {
            return EmptyState(
              icon: Icons.history,
              title: l.noHistoryTitle,
              message: l.noHistoryMessage,
            );
          }
          final filtered = _apply(all);
          final filters = SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                PopupMenuButton<int?>(
                  onSelected: (v) => setState(() => _templateFilter = v),
                  itemBuilder: (_) => [
                    CheckedPopupMenuItem(
                        value: null, checked: _templateFilter == null, child: Text(l.allWorkouts)),
                    for (final t in templates)
                      CheckedPopupMenuItem(
                          value: t.id, checked: _templateFilter == t.id, child: Text(t.template.name)),
                    CheckedPopupMenuItem(
                        value: _noTemplate,
                        checked: _templateFilter == _noTemplate,
                        child: Text(l.withoutTemplate)),
                  ],
                  child: Chip(
                    avatar: const Icon(Icons.filter_list, size: 18),
                    label: Text(_templateFilter == null
                        ? l.allWorkouts
                        : _templateFilter == _noTemplate
                            ? l.withoutTemplate
                            : templates
                                    .where((t) => t.id == _templateFilter)
                                    .map((t) => t.template.name)
                                    .firstOrNull ??
                                l.allWorkouts),
                  ),
                ),
                const SizedBox(width: 8),
                InputChip(
                  avatar: const Icon(Icons.date_range, size: 18),
                  label: Text(_dateFilter == null
                      ? l.anyDate
                      : '${fmtDateShort(context, _dateFilter!.start)} – ${fmtDateShort(context, _dateFilter!.end)}'),
                  onPressed: _pickDates,
                  onDeleted: _dateFilter == null ? null : () => setState(() => _dateFilter = null),
                ),
              ],
            ),
          );

          if (_calendar) {
            final days = <DateTime, List<WorkoutDetail>>{};
            for (final w in filtered) {
              (days[dateOnly(w.date)] ??= []).add(w);
            }
            final selectedList = _selectedDay == null ? const <WorkoutDetail>[] : days[_selectedDay] ?? const [];
            return ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                filters,
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: AppCard(
                    child: MonthCalendar(
                      month: _month,
                      selected: _selectedDay,
                      onMonthChanged: (m) => setState(() => _month = m),
                      onDayTap: (d) => setState(() => _selectedDay = d),
                      styleFor: (d) => days.containsKey(d)
                          ? CalendarDayStyle(
                              fill: theme.colorScheme.primary.withValues(alpha: 0.22),
                              dot: theme.colorScheme.primary)
                          : const CalendarDayStyle(),
                    ),
                  ),
                ),
                if (_selectedDay != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: selectedList.isEmpty
                        ? Text(l.noWorkoutsOnDay(fmtDate(context, _selectedDay!)),
                            style: theme.textTheme.bodyMedium)
                        : Column(children: [
                            for (final w in selectedList)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: WorkoutHistoryTile(workout: w),
                              ),
                          ]),
                  ),
              ],
            );
          }

          // Group by month.
          final widgets = <Widget>[filters];
          DateTime? currentMonth;
          for (final w in filtered) {
            final m = startOfMonth(w.date);
            if (m != currentMonth) {
              currentMonth = m;
              final monthCount = filtered.where((x) => startOfMonth(x.date) == m).length;
              widgets.add(Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                child: SectionHeader('${fmtMonthYear(context, m)} · ${l.workoutsCount(monthCount)}'),
              ));
            }
            widgets.add(Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: WorkoutHistoryTile(workout: w),
            ));
          }
          if (filtered.isEmpty) {
            widgets.add(EmptyState(
                icon: Icons.filter_alt_off,
                title: l.noMatchingWorkouts,
                message: l.noMatchingWorkoutsHint,
                compact: true));
          }
          return ListView(padding: const EdgeInsets.only(bottom: 24), children: widgets);
        },
      ),
    );
  }
}

class WorkoutHistoryTile extends ConsumerWidget {
  const WorkoutHistoryTile({super.key, required this.workout});
  final WorkoutDetail workout;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final unit = ref.watch(settingsProvider.select((s) => s.weightUnit));
    final records = ref.watch(recordsProvider).value ?? const [];
    final prCount = records
        .where((r) =>
            r.workoutId == workout.id &&
            r.previousValue != null &&
            r.type == RecordType.estimatedOneRepMax)
        .length;
    final exercises = workout.exercises.where((e) => e.completedSets.isNotEmpty).toList();
    return AppCard(
      onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => WorkoutDetailScreen(workoutId: workout.id))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(workout.workout.name, style: theme.textTheme.titleMedium)),
              if (prCount > 0)
                Pill(l.prCount(prCount), icon: Icons.military_tech, color: context.colors.gold),
            ],
          ),
          const SizedBox(height: 2),
          Text(fmtDateTime(context, workout.date),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          const SizedBox(height: 10),
          Row(
            children: [
              _Meta(icon: Icons.timer_outlined, text: formatDuration(workout.duration)),
              _Meta(icon: Icons.scale_outlined, text: displayVolume(workout.volume, unit)),
              _Meta(icon: Icons.check_circle_outline, text: l.setsCount(workout.completedSetCount)),
            ],
          ),
          if (exercises.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              exercises.map((e) => '${e.completedSets.length}× ${e.exercise.name}').join(' · '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: 14),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 15, color: theme.colorScheme.primary),
        const SizedBox(width: 4),
        Text(text, style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700)),
      ]),
    );
  }
}
