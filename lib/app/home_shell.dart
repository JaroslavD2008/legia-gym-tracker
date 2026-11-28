import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/providers.dart';
import '../core/utilities/units.dart';
import '../features/dashboard/presentation/dashboard_screen.dart';
import '../features/history/presentation/history_screen.dart';
import '../features/progress/presentation/progress_screen.dart';
import '../features/settings/presentation/more_screen.dart';
import '../features/templates/presentation/templates_screen.dart';
import '../features/workouts/presentation/active_workout_screen.dart';
import '../shared/labels.dart';

/// Root navigation with five tabs and a persistent "workout in progress" bar.
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  static final tabIndex = ValueNotifier<int>(0);

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ValueListenableBuilder<int>(
      valueListenable: HomeShell.tabIndex,
      builder: (context, index, _) {
        return PopScope(
          canPop: index == 0,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) HomeShell.tabIndex.value = 0;
          },
          child: Scaffold(
            body: IndexedStack(
              index: index,
              children: const [
                DashboardScreen(),
                TemplatesScreen(),
                HistoryScreen(),
                ProgressScreen(),
                MoreScreen(),
              ],
            ),
            bottomNavigationBar: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const _ActiveWorkoutBar(),
                NavigationBar(
                  selectedIndex: index,
                  onDestinationSelected: (i) => HomeShell.tabIndex.value = i,
                  destinations: [
                    NavigationDestination(
                        icon: const Icon(Icons.space_dashboard_outlined),
                        selectedIcon: const Icon(Icons.space_dashboard),
                        label: l.navHome),
                    NavigationDestination(
                        icon: const Icon(Icons.fitness_center_outlined),
                        selectedIcon: const Icon(Icons.fitness_center),
                        label: l.navWorkouts),
                    NavigationDestination(
                        icon: const Icon(Icons.history_outlined),
                        selectedIcon: const Icon(Icons.history),
                        label: l.navHistory),
                    NavigationDestination(
                        icon: const Icon(Icons.insights_outlined),
                        selectedIcon: const Icon(Icons.insights),
                        label: l.navProgress),
                    NavigationDestination(
                        icon: const Icon(Icons.menu),
                        selectedIcon: const Icon(Icons.menu_open),
                        label: l.navMore),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ActiveWorkoutBar extends ConsumerStatefulWidget {
  const _ActiveWorkoutBar();

  @override
  ConsumerState<_ActiveWorkoutBar> createState() => _ActiveWorkoutBarState();
}

class _ActiveWorkoutBarState extends ConsumerState<_ActiveWorkoutBar> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && ref.read(activeWorkoutProvider).value != null) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final active = ref.watch(activeWorkoutProvider).value;
    final theme = Theme.of(context);
    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      child: active == null
          ? const SizedBox(width: double.infinity)
          : Material(
              color: theme.colorScheme.primary,
              child: InkWell(
                onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => ActiveWorkoutScreen(workoutId: active.id))),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Row(
                    children: [
                      Icon(Icons.timer_outlined, color: theme.colorScheme.onPrimary, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${active.name} · ${formatClock(DateTime.now().difference(active.startedAt))}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              color: theme.colorScheme.onPrimary, fontWeight: FontWeight.w700),
                        ),
                      ),
                      Text(context.l10n.resume,
                          style: TextStyle(
                              color: theme.colorScheme.onPrimary, fontWeight: FontWeight.w800)),
                      Icon(Icons.chevron_right, color: theme.colorScheme.onPrimary),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
