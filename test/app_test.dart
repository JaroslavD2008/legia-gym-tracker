import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:legia_gym_tracker/app/app.dart';
import 'package:legia_gym_tracker/core/database/app_database.dart';
import 'package:legia_gym_tracker/core/providers.dart';

import 'helpers.dart';

void main() {
  testWidgets('app starts on the dashboard with empty states and navigates tabs',
      (tester) async {
    late AppDatabase db;
    await tester.runAsync(() async {
      db = memoryDb();
      await db.select(db.exercises).get(); // open + seed
    });
    await tester.binding.setSurfaceSize(const Size(420, 900));
    await tester.pumpWidget(ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: const LegiaGymApp(),
    ));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump();

    expect(find.text('Quick Start'), findsOneWidget);

    await tester.tap(find.text('Workouts').last);
    await tester.pump();
    expect(find.text('No templates yet'), findsOneWidget);

    await tester.tap(find.text('Progress').last);
    await tester.pump();
    expect(find.text('No data yet'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() => db.close());
  });
}
