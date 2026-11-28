import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/labels.dart';
import '../../../shared/widgets/common.dart';
import '../../exercises/presentation/exercise_library_screen.dart';
import '../../membership/data/membership_repository.dart';
import '../../membership/presentation/membership_screen.dart';
import '../../personal_records/presentation/records_screen.dart';
import '../../rest_timer/presentation/rest_timer_widgets.dart';
import '../../schedule/presentation/schedule_screen.dart';
import 'settings_screen.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final membership = ref.watch(membershipStatusProvider);
    final streak = ref.watch(streakProvider);
    final exerciseCount = ref.watch(exercisesProvider).value?.length;

    void open(Widget screen) =>
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));

    String? membershipSubtitle() {
      final m = membership;
      if (m == null || m.state == MembershipState.none) return l.noMembershipShort;
      final d = m.daysRemaining ?? 0;
      return d < 0 ? l.membershipExpired : (d == 0 ? l.daysRemaining(d) : '$d ${l.daysRemaining(d)}');
    }

    return Scaffold(
      appBar: AppBar(title: Text(l.navMore)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          _Item(
            icon: Icons.card_membership,
            color: context.colors.success,
            title: l.membershipTitle,
            subtitle: membershipSubtitle(),
            onTap: () => open(const MembershipScreen()),
          ),
          _Item(
            icon: Icons.event_repeat,
            color: Theme.of(context).colorScheme.secondary,
            title: l.scheduleTitle,
            subtitle: streak == null ? null : l.streakValue(streak.current),
            onTap: () => open(const ScheduleScreen()),
          ),
          _Item(
            icon: Icons.military_tech,
            color: context.colors.gold,
            title: l.recordsAndGoals,
            subtitle: l.recordsSubtitle,
            onTap: () => open(const RecordsScreen()),
          ),
          _Item(
            icon: Icons.menu_book,
            color: context.colors.info,
            title: l.exerciseLibrary,
            subtitle: exerciseCount == null ? null : l.exercisesCount(exerciseCount),
            onTap: () => open(const ExerciseLibraryScreen()),
          ),
          _Item(
            icon: Icons.timer,
            color: Theme.of(context).colorScheme.primary,
            title: l.restTimer,
            subtitle: l.restTimerSubtitle,
            onTap: () => open(const RestTimerScreen()),
          ),
          _Item(
            icon: Icons.settings,
            color: context.colors.muted,
            title: l.settings,
            subtitle: l.settingsSubtitle,
            onTap: () => open(const SettingsScreen()),
          ),
        ],
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({required this.icon, required this.color, required this.title, this.subtitle, required this.onTap});
  final IconData icon;
  final Color color;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleMedium),
                if (subtitle != null)
                  Text(subtitle!,
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right),
        ]),
      ),
    );
  }
}
