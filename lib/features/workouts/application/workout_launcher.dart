import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/labels.dart';
import '../../templates/data/template_repository.dart';
import '../presentation/active_workout_screen.dart';

enum _ActiveChoice { resume, discard }

/// Starts a workout and opens the tracking screen. Only one workout can be
/// active at a time; if one exists the user can resume or discard it.
Future<void> startWorkout(
  BuildContext context,
  WidgetRef ref, {
  TemplateDetail? template,
  int? repeatWorkoutId,
}) async {
  final repo = ref.read(workoutRepositoryProvider);
  final l = context.l10n;
  final navigator = Navigator.of(context);
  final active = await repo.getActive();
  if (active != null) {
    if (!context.mounted) return;
    final choice = await showDialog<_ActiveChoice>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.workoutInProgressTitle),
        content: Text(l.workoutInProgressMessage(active.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, _ActiveChoice.discard),
            child: Text(l.discardAndStartNew,
                style: TextStyle(color: Theme.of(ctx).colorScheme.error)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(64, 44)),
            onPressed: () => Navigator.pop(ctx, _ActiveChoice.resume),
            child: Text(l.resume),
          ),
        ],
      ),
    );
    if (choice == null) return;
    if (choice == _ActiveChoice.resume) {
      navigator.push(
          MaterialPageRoute(builder: (_) => ActiveWorkoutScreen(workoutId: active.id)));
      return;
    }
    await repo.cancel(active.id);
  }

  final int id;
  if (template != null) {
    id = await repo.startFromTemplate(template);
  } else if (repeatWorkoutId != null) {
    id = await repo.startFromWorkout(repeatWorkoutId);
  } else {
    id = await repo.startEmpty(l.emptyWorkoutName);
  }
  navigator.push(MaterialPageRoute(builder: (_) => ActiveWorkoutScreen(workoutId: id)));
}

/// Bottom sheet to choose a template or an empty workout.
Future<void> showStartWorkoutSheet(BuildContext context, WidgetRef ref) async {
  final active = await ref.read(workoutRepositoryProvider).getActive();
  if (!context.mounted) return;
  if (active != null) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => ActiveWorkoutScreen(workoutId: active.id)));
    return;
  }
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => Consumer(builder: (ctx, ref, _) {
      final l = ctx.l10n;
      final templates = ref.watch(templatesProvider).value ?? const [];
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        maxChildSize: 0.92,
        builder: (ctx, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            Text(l.startWorkout, style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 12),
            for (final t in templates)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  tileColor: Theme.of(ctx).colorScheme.surfaceContainer,
                  leading: CircleAvatar(
                    backgroundColor:
                        AppColors.templateAccent(t.template.colorIndex).withValues(alpha: 0.18),
                    child: Icon(Icons.fitness_center,
                        color: AppColors.templateAccent(t.template.colorIndex), size: 20),
                  ),
                  title: Text(t.template.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(l.exercisesCount(t.exercises.length)),
                  trailing: const Icon(Icons.play_arrow_rounded),
                  onTap: () {
                    Navigator.pop(ctx);
                    startWorkout(context, ref, template: t);
                  },
                ),
              ),
            ListTile(
              tileColor: Theme.of(ctx).colorScheme.surfaceContainer,
              leading: const CircleAvatar(child: Icon(Icons.add, size: 20)),
              title: Text(l.emptyWorkout, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(l.emptyWorkoutHint),
              onTap: () {
                Navigator.pop(ctx);
                startWorkout(context, ref);
              },
            ),
          ],
        ),
      );
    }),
  );
}
