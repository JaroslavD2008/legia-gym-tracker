import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/labels.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/steppers.dart';
import '../../exercises/presentation/exercise_library_screen.dart';
import '../data/template_repository.dart';

const restOptions = <int?>[null, 30, 45, 60, 90, 120, 150, 180, 240, 300];

class TemplateEditScreen extends ConsumerStatefulWidget {
  const TemplateEditScreen({super.key, this.templateId});
  final int? templateId;

  @override
  ConsumerState<TemplateEditScreen> createState() => _TemplateEditScreenState();
}

class _TemplateEditScreenState extends ConsumerState<TemplateEditScreen> {
  final _name = TextEditingController();
  final _notes = TextEditingController();
  final List<TemplateExerciseDraft> _items = [];
  int _color = 0;
  bool _loading = true;
  bool _dirty = false;
  bool _saving = false;
  String? _nameError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (widget.templateId != null) {
      final t = await ref.read(templateRepositoryProvider).getById(widget.templateId!);
      if (t != null) {
        _name.text = t.template.name;
        _notes.text = t.template.notes ?? '';
        _color = t.template.colorIndex;
        _items.addAll([
          for (final e in t.exercises)
            TemplateExerciseDraft(
              exercise: e.exercise,
              sets: e.entry.sets,
              targetReps: e.entry.targetReps,
              restSeconds: e.entry.restSeconds,
              notes: e.entry.notes,
            ),
        ]);
      }
    } else {
      final count = ref.read(templatesProvider).value?.length ?? 0;
      _color = count % AppColors.templateAccents.length;
    }
    _name.addListener(_markDirty);
    _notes.addListener(_markDirty);
    if (mounted) setState(() => _loading = false);
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  @override
  void dispose() {
    _name.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _addExercises() async {
    final picked = await pickExercises(context);
    if (picked == null || picked.isEmpty) return;
    setState(() {
      _items.addAll(picked.map((e) => TemplateExerciseDraft(exercise: e)));
      _dirty = true;
    });
  }

  Future<void> _save() async {
    final l = context.l10n;
    if (_name.text.trim().isEmpty) {
      setState(() => _nameError = l.fieldRequired);
      return;
    }
    if (_items.isEmpty) {
      showSnack(context, l.templateNeedsExercise);
      return;
    }
    setState(() => _saving = true);
    try {
      await ref.read(templateRepositoryProvider).save(
            id: widget.templateId,
            name: _name.text,
            notes: _notes.text,
            colorIndex: _color,
            exercises: _items,
          );
      if (mounted) {
        _dirty = false;
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) showSnack(context, l.genericError('$e'));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _editNotes(TemplateExerciseDraft d) async {
    final l = context.l10n;
    final v = await textInputDialog(context,
        title: l.exerciseNotes, initial: d.notes, maxLines: 3, maxLength: 300, allowEmpty: true);
    if (v != null) {
      setState(() {
        d.notes = v.trim().isEmpty ? null : v.trim();
        _dirty = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final discard = await confirmDialog(context,
            title: l.discardChangesTitle,
            message: l.discardChangesMessage,
            confirmLabel: l.discard,
            destructive: true);
        if (discard && context.mounted) {
          setState(() => _dirty = false);
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.templateId == null ? l.newTemplate : l.editTemplate),
          actions: [
            TextButton(
              onPressed: _saving || _loading ? null : _save,
              child: Text(l.save, style: const TextStyle(fontWeight: FontWeight.w800)),
            ),
            const SizedBox(width: 8),
          ],
        ),
        floatingActionButton: _loading
            ? null
            : FloatingActionButton.extended(
                onPressed: _addExercises,
                icon: const Icon(Icons.add),
                label: Text(l.addExercises),
              ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : ReorderableListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
                buildDefaultDragHandles: false,
                header: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _name,
                      maxLength: 60,
                      textCapitalization: TextCapitalization.words,
                      style: theme.textTheme.titleLarge,
                      decoration: InputDecoration(
                        labelText: l.templateName,
                        hintText: l.templateNameHint,
                        errorText: _nameError,
                      ),
                      onChanged: (_) {
                        if (_nameError != null) setState(() => _nameError = null);
                      },
                    ),
                    TextField(
                      controller: _notes,
                      maxLines: 2,
                      maxLength: 300,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(labelText: l.notesOptional),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        for (var i = 0; i < AppColors.templateAccents.length; i++)
                          GestureDetector(
                            onTap: () => setState(() {
                              _color = i;
                              _dirty = true;
                            }),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              margin: const EdgeInsets.only(right: 10),
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: AppColors.templateAccents[i],
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: _color == i ? theme.colorScheme.onSurface : Colors.transparent,
                                  width: 3,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    SectionHeader(l.exercisesCount(_items.length)),
                    if (_items.isEmpty)
                      EmptyState(
                        compact: true,
                        icon: Icons.playlist_add,
                        title: l.noExercisesInTemplate,
                        message: l.noExercisesInTemplateHint,
                      ),
                  ],
                ),
                itemCount: _items.length,
                onReorderItem: (oldIndex, newIndex) {
                  setState(() {
                    _items.insert(newIndex, _items.removeAt(oldIndex));
                    _dirty = true;
                  });
                },
                itemBuilder: (context, i) {
                  final d = _items[i];
                  return Padding(
                    key: ObjectKey(d),
                    padding: const EdgeInsets.only(bottom: 10),
                    child: AppCard(
                      padding: const EdgeInsets.fromLTRB(4, 8, 12, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              ReorderableDragStartListener(
                                index: i,
                                child: const Padding(
                                  padding: EdgeInsets.all(8),
                                  child: Icon(Icons.drag_indicator),
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(d.exercise.name, style: theme.textTheme.titleMedium),
                                    Text(muscleLabel(l, d.exercise.primaryMuscle),
                                        style: theme.textTheme.bodySmall?.copyWith(
                                            color: theme.colorScheme.onSurfaceVariant)),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: l.exerciseNotes,
                                icon: Icon(d.notes == null
                                    ? Icons.sticky_note_2_outlined
                                    : Icons.sticky_note_2),
                                onPressed: () => _editNotes(d),
                              ),
                              IconButton(
                                tooltip: l.remove,
                                icon: const Icon(Icons.close),
                                onPressed: () => setState(() {
                                  _items.removeAt(i);
                                  _dirty = true;
                                }),
                              ),
                            ],
                          ),
                          if (d.notes != null)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(44, 0, 0, 6),
                              child: Text(d.notes!,
                                  style: theme.textTheme.bodySmall
                                      ?.copyWith(fontStyle: FontStyle.italic)),
                            ),
                          Padding(
                            padding: const EdgeInsets.only(left: 12),
                            child: Wrap(
                              spacing: 12,
                              runSpacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                LabeledStepper(
                                  label: l.sets,
                                  value: d.sets,
                                  min: 1,
                                  max: 20,
                                  onChanged: (v) => setState(() {
                                    d.sets = v;
                                    _dirty = true;
                                  }),
                                ),
                                LabeledStepper(
                                  label: l.targetReps,
                                  value: d.targetReps,
                                  min: 1,
                                  max: 100,
                                  onChanged: (v) => setState(() {
                                    d.targetReps = v;
                                    _dirty = true;
                                  }),
                                ),
                                DropdownButton<int?>(
                                  value: d.restSeconds,
                                  underline: const SizedBox.shrink(),
                                  borderRadius: BorderRadius.circular(14),
                                  items: [
                                    for (final r in restOptions)
                                      DropdownMenuItem(
                                        value: r,
                                        child: Text(r == null ? l.restDefault : l.restSeconds(r)),
                                      ),
                                  ],
                                  onChanged: (v) => setState(() {
                                    d.restSeconds = v;
                                    _dirty = true;
                                  }),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
