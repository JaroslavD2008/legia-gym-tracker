import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/enums.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers.dart';
import '../../../shared/labels.dart';
import '../../../shared/widgets/common.dart';
import '../../progress/presentation/exercise_progress_screen.dart';
import 'exercise_edit_screen.dart';

/// Opens the library in picking mode and returns the chosen exercises.
Future<List<Exercise>?> pickExercises(BuildContext context, {bool multi = true}) {
  return Navigator.of(context).push<List<Exercise>>(MaterialPageRoute(
    builder: (_) => ExerciseLibraryScreen(picking: true, multi: multi),
    fullscreenDialog: true,
  ));
}

class ExerciseLibraryScreen extends ConsumerStatefulWidget {
  const ExerciseLibraryScreen({super.key, this.picking = false, this.multi = true});
  final bool picking;
  final bool multi;

  @override
  ConsumerState<ExerciseLibraryScreen> createState() => _ExerciseLibraryScreenState();
}

class _ExerciseLibraryScreenState extends ConsumerState<ExerciseLibraryScreen> {
  final _search = TextEditingController();
  MuscleGroup? _muscle;
  Equipment? _equipment;
  final List<Exercise> _selected = [];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Exercise> _filter(List<Exercise> all) {
    final q = _search.text.trim().toLowerCase();
    return all.where((e) {
      if (_muscle != null &&
          e.primaryMuscle != _muscle &&
          !e.secondaryMuscleList.contains(_muscle)) {
        return false;
      }
      if (_equipment != null && e.equipment != _equipment) return false;
      if (q.isNotEmpty && !e.name.toLowerCase().contains(q)) return false;
      return true;
    }).toList();
  }

  void _toggle(Exercise e) {
    if (!widget.multi) {
      Navigator.pop(context, [e]);
      return;
    }
    setState(() {
      final i = _selected.indexWhere((s) => s.id == e.id);
      i >= 0 ? _selected.removeAt(i) : _selected.add(e);
    });
  }

  Future<void> _create() async {
    final id = await Navigator.of(context).push<int>(
        MaterialPageRoute(builder: (_) => ExerciseEditScreen(initialName: _search.text.trim())));
    if (id == null || !widget.picking) return;
    final ex = await ref.read(exerciseRepositoryProvider).getById(id);
    if (ex != null && mounted) _toggle(ex);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final exercises = ref.watch(exercisesProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.picking ? l.addExercises : l.exerciseLibrary),
        actions: [
          PopupMenuButton<Equipment?>(
            tooltip: l.filterEquipment,
            icon: Badge(
              isLabelVisible: _equipment != null,
              smallSize: 8,
              child: const Icon(Icons.tune),
            ),
            onSelected: (v) => setState(() => _equipment = v),
            itemBuilder: (ctx) => [
              CheckedPopupMenuItem(
                  value: null, checked: _equipment == null, child: Text(l.allEquipment)),
              for (final e in Equipment.values)
                CheckedPopupMenuItem(
                    value: e, checked: _equipment == e, child: Text(equipmentLabel(l, e))),
            ],
          ),
          IconButton(
              tooltip: l.createExercise, icon: const Icon(Icons.add), onPressed: _create),
        ],
      ),
      floatingActionButton: widget.picking && widget.multi && _selected.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.pop(context, _selected),
              icon: const Icon(Icons.check),
              label: Text(l.addSelected(_selected.length)),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: l.searchExercises,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(_search.clear),
                      ),
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(l.all),
                    selected: _muscle == null,
                    onSelected: (_) => setState(() => _muscle = null),
                  ),
                ),
                for (final m in MuscleGroup.values)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(muscleLabel(l, m)),
                      selected: _muscle == m,
                      onSelected: (_) => setState(() => _muscle = _muscle == m ? null : m),
                    ),
                  ),
              ],
            ),
          ),
          if (_equipment != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: InputChip(
                  label: Text(equipmentLabel(l, _equipment!)),
                  onDeleted: () => setState(() => _equipment = null),
                ),
              ),
            ),
          Expanded(
            child: AsyncView(
              value: exercises,
              data: (all) {
                final list = _filter(all);
                if (list.isEmpty) {
                  return EmptyState(
                    icon: Icons.search_off,
                    title: l.noExercisesFound,
                    message: l.noExercisesFoundHint,
                    actionLabel: l.createExercise,
                    onAction: _create,
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 6),
                  itemBuilder: (context, i) {
                    final e = list[i];
                    final selected = _selected.any((s) => s.id == e.id);
                    return ListTile(
                      tileColor: selected
                          ? theme.colorScheme.primary.withValues(alpha: 0.12)
                          : theme.colorScheme.surfaceContainer,
                      leading: CircleAvatar(
                        backgroundColor: theme.colorScheme.surfaceContainerHighest,
                        child: Icon(muscleIcon(e.primaryMuscle),
                            size: 20, color: theme.colorScheme.primary),
                      ),
                      title: Text(e.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(
                          '${muscleLabel(l, e.primaryMuscle)} · ${equipmentLabel(l, e.equipment)}'),
                      trailing: widget.picking
                          ? (widget.multi
                              ? Checkbox(value: selected, onChanged: (_) => _toggle(e))
                              : const Icon(Icons.add_circle_outline))
                          : (e.isCustom ? Pill(l.custom, color: theme.colorScheme.secondary) : null),
                      onTap: widget.picking
                          ? () => _toggle(e)
                          : () => Navigator.of(context).push(MaterialPageRoute(
                              builder: (_) => ExerciseProgressScreen(exerciseId: e.id))),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
