import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/enums.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers.dart';
import '../../../shared/labels.dart';
import '../../../shared/widgets/common.dart';

/// Create (when [exercise] is null) or edit an exercise. Pops with its id.
class ExerciseEditScreen extends ConsumerStatefulWidget {
  const ExerciseEditScreen({super.key, this.exercise, this.initialName});
  final Exercise? exercise;
  final String? initialName;

  @override
  ConsumerState<ExerciseEditScreen> createState() => _ExerciseEditScreenState();
}

class _ExerciseEditScreenState extends ConsumerState<ExerciseEditScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _description;
  late MuscleGroup _primary;
  late Equipment _equipment;
  late Set<MuscleGroup> _secondary;
  bool _saving = false;
  String? _nameError;

  @override
  void initState() {
    super.initState();
    final e = widget.exercise;
    _name = TextEditingController(text: e?.name ?? widget.initialName ?? '');
    _description = TextEditingController(text: e?.description ?? '');
    _primary = e?.primaryMuscle ?? MuscleGroup.chest;
    _equipment = e?.equipment ?? Equipment.machine;
    _secondary = {...?e?.secondaryMuscleList};
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = context.l10n;
    setState(() => _nameError = null);
    if (!_form.currentState!.validate()) return;
    final repo = ref.read(exerciseRepositoryProvider);
    setState(() => _saving = true);
    try {
      if (await repo.nameExists(_name.text, exceptId: widget.exercise?.id)) {
        setState(() => _nameError = l.exerciseNameExists);
        return;
      }
      final secondary = _secondary.where((m) => m != _primary).toList();
      int id;
      if (widget.exercise == null) {
        id = await repo.create(
          name: _name.text,
          primary: _primary,
          equipment: _equipment,
          secondary: secondary,
          description: _description.text,
        );
      } else {
        id = widget.exercise!.id;
        await repo.update(id,
            name: _name.text,
            primary: _primary,
            equipment: _equipment,
            secondary: secondary,
            description: _description.text);
      }
      if (mounted) Navigator.pop(context, id);
    } catch (e) {
      if (mounted) showSnack(context, l.genericError('$e'));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.exercise == null ? l.newExercise : l.editExercise),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(l.save),
          ),
        ),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _name,
              autofocus: widget.exercise == null,
              textCapitalization: TextCapitalization.words,
              maxLength: 80,
              decoration: InputDecoration(labelText: l.exerciseName, errorText: _nameError),
              validator: (v) => (v == null || v.trim().isEmpty) ? l.fieldRequired : null,
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<MuscleGroup>(
              initialValue: _primary,
              decoration: InputDecoration(labelText: l.primaryMuscle),
              items: [
                for (final m in MuscleGroup.values)
                  DropdownMenuItem(value: m, child: Text(muscleLabel(l, m))),
              ],
              onChanged: (v) => setState(() => _primary = v ?? _primary),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<Equipment>(
              initialValue: _equipment,
              decoration: InputDecoration(labelText: l.equipment),
              items: [
                for (final e in Equipment.values)
                  DropdownMenuItem(value: e, child: Text(equipmentLabel(l, e))),
              ],
              onChanged: (v) => setState(() => _equipment = v ?? _equipment),
            ),
            const SizedBox(height: 20),
            Text(l.secondaryMuscles, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final m in MuscleGroup.values)
                  if (m != _primary)
                    FilterChip(
                      label: Text(muscleLabel(l, m)),
                      selected: _secondary.contains(m),
                      onSelected: (s) =>
                          setState(() => s ? _secondary.add(m) : _secondary.remove(m)),
                    ),
              ],
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _description,
              maxLines: 4,
              maxLength: 500,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l.descriptionOptional,
                alignLabelWithHint: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
