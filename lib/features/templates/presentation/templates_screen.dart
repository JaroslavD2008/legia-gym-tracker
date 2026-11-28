import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/labels.dart';
import '../../../shared/widgets/common.dart';
import '../../workouts/application/workout_launcher.dart';
import '../data/template_repository.dart';
import 'template_edit_screen.dart';

class TemplatesScreen extends ConsumerWidget {
  const TemplatesScreen({super.key});

  Future<void> _addStarters(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final n = await ref.read(templateRepositoryProvider).createStarterTemplates();
    if (context.mounted) showSnack(context, l.starterTemplatesCreated(n));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final templates = ref.watch(templatesProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.workoutsTitle)),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'new_template',
        onPressed: () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => const TemplateEditScreen())),
        icon: const Icon(Icons.add),
        label: Text(l.newTemplate),
      ),
      body: AsyncView(
        value: templates,
        data: (list) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
            children: [
              AppCard(
                onTap: () => startWorkout(context, ref),
                child: Row(
                  children: [
                    const CircleAvatar(child: Icon(Icons.bolt)),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.emptyWorkout,
                              style: Theme.of(context).textTheme.titleMedium),
                          Text(l.emptyWorkoutHint,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant)),
                        ],
                      ),
                    ),
                    const Icon(Icons.play_arrow_rounded),
                  ],
                ),
              ),
              SectionHeader(l.myTemplates),
              if (list.isEmpty)
                EmptyState(
                  icon: Icons.list_alt,
                  title: l.noTemplatesTitle,
                  message: l.noTemplatesMessage,
                  actionLabel: l.createTemplate,
                  onAction: () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => const TemplateEditScreen())),
                  secondaryLabel: l.addStarterTemplates,
                  onSecondary: () => _addStarters(context, ref),
                )
              else
                for (final t in list)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TemplateCard(template: t),
                  ),
            ],
          );
        },
      ),
    );
  }
}

class TemplateCard extends ConsumerWidget {
  const TemplateCard({super.key, required this.template});
  final TemplateDetail template;

  Future<void> _menu(BuildContext context, WidgetRef ref, String action) async {
    final l = context.l10n;
    final repo = ref.read(templateRepositoryProvider);
    switch (action) {
      case 'edit':
        Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => TemplateEditScreen(templateId: template.id)));
      case 'duplicate':
        await repo.duplicate(template.id, l.copyOf(template.template.name));
        if (context.mounted) showSnack(context, l.templateDuplicated);
      case 'delete':
        final ok = await confirmDialog(context,
            title: l.deleteTemplateTitle,
            message: l.deleteTemplateMessage(template.template.name),
            confirmLabel: l.delete,
            destructive: true);
        if (ok) await repo.delete(template.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final accent = AppColors.templateAccent(template.template.colorIndex);
    final names = template.exercises.map((e) => e.exercise.name).toList();
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => TemplateEditScreen(templateId: template.id))),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 6,
              decoration: BoxDecoration(
                color: accent,
                borderRadius: const BorderRadius.horizontal(left: Radius.circular(AppTheme.radius)),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 4, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(template.template.name,
                              style: theme.textTheme.titleLarge),
                        ),
                        PopupMenuButton<String>(
                          onSelected: (a) => _menu(context, ref, a),
                          itemBuilder: (_) => [
                            PopupMenuItem(value: 'edit', child: Text(l.edit)),
                            PopupMenuItem(value: 'duplicate', child: Text(l.duplicate)),
                            PopupMenuItem(value: 'delete', child: Text(l.delete)),
                          ],
                        ),
                      ],
                    ),
                    Text(
                      '${l.exercisesCount(template.exercises.length)} · ${l.setsCount(template.totalSets)}',
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: accent, fontWeight: FontWeight.w700),
                    ),
                    if (names.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        names.join(' · '),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(46),
                          backgroundColor: accent,
                          foregroundColor: Colors.black,
                        ),
                        onPressed: template.exercises.isEmpty
                            ? null
                            : () => startWorkout(context, ref, template: template),
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: Text(l.startWorkout),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
