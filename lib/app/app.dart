import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_theme.dart';
import '../features/membership/application/membership_reminders.dart';
import '../features/settings/application/settings_controller.dart';
import '../l10n/app_localizations.dart';
import 'home_shell.dart';

class LegiaGymApp extends ConsumerStatefulWidget {
  const LegiaGymApp({super.key});

  @override
  ConsumerState<LegiaGymApp> createState() => _LegiaGymAppState();
}

class _LegiaGymAppState extends ConsumerState<LegiaGymApp> {
  @override
  void initState() {
    super.initState();
    // Make sure reminders reflect the stored membership after a reinstall,
    // restore or time zone change.
    Future.microtask(() => ref.read(membershipRemindersProvider).sync());
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(settingsProvider.select((s) => s.themeMode));
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      // English only for now; add ARB files in lib/l10n to support more.
      locale: const Locale('en'),
      home: const HomeShell(),
    );
  }
}
