import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/enums.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utilities/units.dart';
import '../../../shared/labels.dart';
import '../../../shared/widgets/common.dart';
import '../../exercises/presentation/exercise_library_screen.dart';
import '../../settings/application/settings_controller.dart';
import '../data/records_repository.dart';

Future<void> showGoalEditSheet(BuildContext context, {Exercise? exercise}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: _GoalForm(exercise: exercise),
    ),
  );
}

class _GoalForm extends ConsumerStatefulWidget {
  const _GoalForm({this.exercise});
  final Exercise? exercise;

  @override
  ConsumerState<_GoalForm> createState() => _GoalFormState();
}

class _GoalFormState extends ConsumerState<_GoalForm> {
  Exercise? _exercise;
  GoalType _type = GoalType.maxWeight;
  final _target = TextEditingController();
  DateTime? _deadline;
  String? _error;

  @override
  void initState() {
    super.initState();
    _exercise = widget.exercise;
  }

  @override
  void dispose() {
    _target.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = context.l10n;
    final unit = ref.read(settingsProvider).weightUnit;
    final value = parseDecimal(_target.text);
    if (_exercise == null) {
      setState(() => _error = l.chooseExercise);
      return;
    }
    if (value == null || value <= 0) {
      setState(() => _error = l.enterPositiveNumber);
      return;
    }
    final target = _type == GoalType.maxReps ? value.roundToDouble() : unitToKg(value, unit);
    await ref.read(recordsRepositoryProvider).addGoal(
          exerciseId: _exercise!.id,
          type: _type,
          target: target,
          deadline: _deadline,
        );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final unit = ref.watch(settingsProvider.select((s) => s.weightUnit));
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.newGoal, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            ListTile(
              tileColor: Theme.of(context).colorScheme.surfaceContainerHigh,
              leading: const Icon(Icons.fitness_center),
              title: Text(_exercise?.name ?? l.chooseExercise),
              trailing: const Icon(Icons.chevron_right),
              onTap: widget.exercise != null
                  ? null
                  : () async {
                      final p = await pickExercises(context, multi: false);
                      if (p != null && p.isNotEmpty) setState(() => _exercise = p.first);
                    },
            ),
            const SizedBox(height: 12),
            SegmentedButton<GoalType>(
              showSelectedIcon: false,
              segments: [
                for (final t in GoalType.values)
                  ButtonSegment(value: t, label: Text(goalTypeLabel(l, t), textAlign: TextAlign.center)),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() => _type = s.first),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _target,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: l.target,
                suffixText: _type == GoalType.maxReps ? l.repsShort : unitLabel(unit),
                errorText: _error,
              ),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now().add(const Duration(days: 30)),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 3650)),
                );
                if (d != null) setState(() => _deadline = d);
              },
              icon: const Icon(Icons.event),
              label: Text(_deadline == null
                  ? l.deadlineOptional
                  : l.deadlineValue(fmtDate(context, _deadline!))),
            ),
            const SizedBox(height: 8),
            FilledButton(onPressed: _save, child: Text(l.save)),
          ],
        ),
      ),
    );
  }
}

/// A goal with a progress bar towards its target.
class GoalTile extends ConsumerWidget {
  const GoalTile({super.key, required this.goal, required this.exerciseName, required this.records});
  final Goal goal;
  final String exerciseName;
  final List<PersonalRecord> records;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final unit = ref.watch(settingsProvider.select((s) => s.weightUnit));
    final type = recordTypeForGoal(goal.type);
    final current = records
        .where((r) => r.exerciseId == goal.exerciseId && r.type == type)
        .fold(0.0, (a, r) => r.value > a ? r.value : a);
    final ratio = goal.target <= 0 ? 0.0 : (current / goal.target).clamp(0.0, 1.0);
    final achieved = goal.achievedAt != null;
    String fmt(double v) =>
        goal.type == GoalType.maxReps ? formatNumber(v, decimals: 0) : displayWeightWithUnit(v, unit);
    return AppCard(
      borderColor: achieved ? context.colors.success.withValues(alpha: 0.5) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(achieved ? Icons.verified : Icons.flag_outlined,
                  color: achieved ? context.colors.success : theme.colorScheme.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(exerciseName, style: theme.textTheme.titleSmall),
                    Text('${goalTypeLabel(l, goal.type)} · ${fmt(goal.target)}',
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                  ],
                ),
              ),
              IconButton(
                tooltip: l.delete,
                icon: const Icon(Icons.delete_outline),
                onPressed: () => ref.read(recordsRepositoryProvider).deleteGoal(goal.id),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              color: achieved ? context.colors.success : null,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            achieved
                ? l.goalAchievedOn(fmtDate(context, goal.achievedAt!))
                : '${fmt(current)} / ${fmt(goal.target)} · ${(ratio * 100).round()}%'
                    '${goal.deadline != null ? ' · ${l.deadlineValue(fmtDate(context, goal.deadline!))}' : ''}',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
