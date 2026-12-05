import 'dart:io';

import 'package:expense_tracker/app.dart';
import 'package:expense_tracker/core/di/injector.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

/// End to end through the real widget tree, DI and Hive storage:
/// add an expense and see it listed; start in Arabic and check RTL.
void main() {
  late Directory dir;

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('smoke');
    Hive.init(dir.path);
    await openBoxes();
    await getIt.reset();
    configureDependencies();
  });

  tearDown(() async {
    await Hive.close();
    dir.deleteSync(recursive: true);
  });

  testWidgets('add expense and see it in the list', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(const ExpenseTrackerApp());
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();

    expect(find.text('No expenses this month'), findsOneWidget);

    await tester.tap(find.text('Add expense'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Coffee');
    await tester.enterText(find.byType(TextFormField).at(1), '45.5');
    // Hive does real file IO, so the save has to run outside fake async.
    await tester.runAsync(() async {
      await tester.tap(find.text('Save'));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Coffee'), findsOneWidget);
    expect(find.textContaining('45.50'), findsWidgets);
  });

  testWidgets('saved Arabic setting renders RTL', (tester) async {
    await tester.runAsync(() async {
      await Hive.box<String>('settings').put('language', 'ar');
      await tester.pumpWidget(const ExpenseTrackerApp());
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();

    expect(find.text('الإعدادات'), findsWidgets);
    expect(
      Directionality.of(tester.element(find.byType(Scaffold).first)),
      TextDirection.rtl,
    );
  });
}
