import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';

class TemplateDetail {
  const TemplateDetail({required this.template, required this.exercises});
  final WorkoutTemplate template;
  final List<TemplateExerciseDetail> exercises;

  int get id => template.id;
  int get totalSets => exercises.fold(0, (a, e) => a + e.entry.sets);
}

class TemplateExerciseDetail {
  const TemplateExerciseDetail({required this.entry, required this.exercise});
  final TemplateExercise entry;
  final Exercise exercise;
}

/// Editable draft of one template exercise, used by the template editor.
class TemplateExerciseDraft {
  TemplateExerciseDraft({
    required this.exercise,
    this.sets = 3,
    this.targetReps = 10,
    this.restSeconds,
    this.notes,
  });

  final Exercise exercise;
  int sets;
  int targetReps;
  int? restSeconds;
  String? notes;
}

class TemplateRepository {
  TemplateRepository(this._db);
  final AppDatabase _db;

  Stream<List<TemplateDetail>> watchAll() {
    final q = _db.select(_db.workoutTemplates).join([
      leftOuterJoin(_db.templateExercises,
          _db.templateExercises.templateId.equalsExp(_db.workoutTemplates.id)),
      leftOuterJoin(_db.exercises,
          _db.exercises.id.equalsExp(_db.templateExercises.exerciseId)),
    ])
      ..orderBy([
        OrderingTerm.asc(_db.workoutTemplates.name.collate(Collate.noCase)),
        OrderingTerm.asc(_db.templateExercises.position),
      ]);
    return q.watch().map(_group);
  }

  Stream<TemplateDetail?> watchById(int id) =>
      watchAll().map((all) => _firstWhereOrNull(all, (t) => t.id == id));

  Future<TemplateDetail?> getById(int id) async {
    final q = _db.select(_db.workoutTemplates).join([
      leftOuterJoin(_db.templateExercises,
          _db.templateExercises.templateId.equalsExp(_db.workoutTemplates.id)),
      leftOuterJoin(_db.exercises,
          _db.exercises.id.equalsExp(_db.templateExercises.exerciseId)),
    ])
      ..where(_db.workoutTemplates.id.equals(id))
      ..orderBy([OrderingTerm.asc(_db.templateExercises.position)]);
    final grouped = _group(await q.get());
    return grouped.isEmpty ? null : grouped.first;
  }

  List<TemplateDetail> _group(List<TypedResult> rows) {
    final order = <int>[];
    final templates = <int, WorkoutTemplate>{};
    final items = <int, List<TemplateExerciseDetail>>{};
    for (final r in rows) {
      final t = r.readTable(_db.workoutTemplates);
      if (!templates.containsKey(t.id)) {
        templates[t.id] = t;
        items[t.id] = [];
        order.add(t.id);
      }
      final te = r.readTableOrNull(_db.templateExercises);
      final ex = r.readTableOrNull(_db.exercises);
      if (te != null && ex != null) {
        items[t.id]!.add(TemplateExerciseDetail(entry: te, exercise: ex));
      }
    }
    return [
      for (final id in order)
        TemplateDetail(template: templates[id]!, exercises: items[id]!),
    ];
  }

  /// Creates or replaces a template and its exercise list atomically.
  Future<int> save({
    int? id,
    required String name,
    String? notes,
    int colorIndex = 0,
    required List<TemplateExerciseDraft> exercises,
  }) {
    return _db.transaction(() async {
      final now = DateTime.now();
      final cleanNotes = (notes == null || notes.trim().isEmpty) ? null : notes.trim();
      int templateId;
      if (id == null) {
        templateId = await _db.into(_db.workoutTemplates).insert(
              WorkoutTemplatesCompanion.insert(
                name: name.trim(),
                notes: Value(cleanNotes),
                colorIndex: Value(colorIndex),
              ),
            );
      } else {
        templateId = id;
        await (_db.update(_db.workoutTemplates)..where((t) => t.id.equals(id)))
            .write(WorkoutTemplatesCompanion(
          name: Value(name.trim()),
          notes: Value(cleanNotes),
          colorIndex: Value(colorIndex),
          updatedAt: Value(now),
        ));
        await (_db.delete(_db.templateExercises)
              ..where((t) => t.templateId.equals(id)))
            .go();
      }
      await _db.batch((b) {
        b.insertAll(_db.templateExercises, [
          for (var i = 0; i < exercises.length; i++)
            TemplateExercisesCompanion.insert(
              templateId: templateId,
              exerciseId: exercises[i].exercise.id,
              position: i,
              sets: Value(exercises[i].sets.clamp(1, 20)),
              targetReps: Value(exercises[i].targetReps.clamp(1, 100)),
              restSeconds: Value(exercises[i].restSeconds),
              notes: Value((exercises[i].notes?.trim().isEmpty ?? true)
                  ? null
                  : exercises[i].notes!.trim()),
            ),
        ]);
      });
      return templateId;
    });
  }

  /// Deleting a template never deletes workout history: workouts keep their
  /// snapshot name and their template reference is set to NULL.
  Future<void> delete(int id) =>
      (_db.delete(_db.workoutTemplates)..where((t) => t.id.equals(id))).go();

  Future<int> duplicate(int id, String newName) async {
    final t = await getById(id);
    if (t == null) throw StateError('Template $id not found');
    return save(
      name: newName,
      notes: t.template.notes,
      colorIndex: t.template.colorIndex,
      exercises: [
        for (final e in t.exercises)
          TemplateExerciseDraft(
            exercise: e.exercise,
            sets: e.entry.sets,
            targetReps: e.entry.targetReps,
            restSeconds: e.entry.restSeconds,
            notes: e.entry.notes,
          ),
      ],
    );
  }

  /// Creates a set of common starter templates from the exercise library.
  /// Only exercises that still exist in the library are used.
  Future<int> createStarterTemplates() async {
    final all = await (_db.select(_db.exercises)
          ..where((e) => e.isArchived.equals(false)))
        .get();
    final byName = {for (final e in all) e.name.toLowerCase(): e};
    final plans = <String, List<(String, int, int)>>{
      'Push Day': [
        ('Bench Press', 4, 8),
        ('Incline Dumbbell Press', 3, 10),
        ('Shoulder Press Machine', 3, 10),
        ('Lateral Raise', 3, 15),
        ('Triceps Pushdown', 3, 12),
      ],
      'Pull Day': [
        ('Lat Pulldown', 4, 10),
        ('Seated Cable Row', 3, 10),
        ('One-Arm Dumbbell Row', 3, 10),
        ('Face Pull', 3, 15),
        ('Dumbbell Curl', 3, 12),
      ],
      'Leg Day': [
        ('Back Squat', 4, 8),
        ('Leg Press', 3, 12),
        ('Romanian Deadlift', 3, 10),
        ('Lying Leg Curl', 3, 12),
        ('Standing Calf Raise', 4, 15),
      ],
      'Full Body': [
        ('Back Squat', 3, 8),
        ('Bench Press', 3, 8),
        ('Barbell Row', 3, 8),
        ('Overhead Press', 3, 10),
        ('Plank', 3, 1),
      ],
    };
    final existing = (await _db.select(_db.workoutTemplates).get())
        .map((t) => t.name.toLowerCase())
        .toSet();
    var created = 0;
    var color = 0;
    for (final entry in plans.entries) {
      color++;
      if (existing.contains(entry.key.toLowerCase())) continue;
      final drafts = [
        for (final (name, sets, reps) in entry.value)
          if (byName[name.toLowerCase()] != null)
            TemplateExerciseDraft(
                exercise: byName[name.toLowerCase()]!, sets: sets, targetReps: reps),
      ];
      if (drafts.isEmpty) continue;
      await save(name: entry.key, exercises: drafts, colorIndex: color % 6);
      created++;
    }
    return created;
  }
}

T? _firstWhereOrNull<T>(Iterable<T> items, bool Function(T) test) {
  for (final i in items) {
    if (test(i)) return i;
  }
  return null;
}
