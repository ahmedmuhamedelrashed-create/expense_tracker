import 'dart:io';

import 'package:expense_tracker/core/sync/remote_sync_service.dart';
import 'package:expense_tracker/features/expenses/data/datasources/expense_local_data_source.dart';
import 'package:expense_tracker/features/expenses/data/models/expense_model.dart';
import 'package:expense_tracker/features/expenses/data/repositories/expense_repository_impl.dart';
import 'package:expense_tracker/features/expenses/domain/entities/expense_category.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import '../../support/fakes.dart';

void main() {
  late Directory dir;
  late Box<Map<dynamic, dynamic>> box;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('hive_test');
    Hive.init(dir.path);
    box = await Hive.openBox<Map<dynamic, dynamic>>('expenses');
  });

  tearDown(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  test('map round trip keeps every field', () {
    final e = makeExpense(category: ExpenseCategory.health).copyWith(note: 'n');
    expect(expenseFromMap(e.toMap()), e);
  });

  test('unknown category name falls back to other', () {
    final map = makeExpense().toMap()..['category'] = 'from_the_future';
    expect(expenseFromMap(map).category, ExpenseCategory.other);
  });

  test('add, update, delete are persisted and streamed newest first', () async {
    final repo = ExpenseRepositoryImpl(
      ExpenseLocalDataSource(box),
      const NoopRemoteSyncService(),
    );
    final emissions = <List<String>>[];
    final sub = repo.watchAll().listen(
      (list) => emissions.add(list.map((e) => e.id).toList()),
    );
    // Let the initial (empty) emission arrive before writing.
    await Future<void>.delayed(const Duration(milliseconds: 10));

    Future<void> settle() =>
        Future<void>.delayed(const Duration(milliseconds: 10));
    await repo.add(makeExpense(id: 'old', date: DateTime(2026, 12, 1)));
    await settle();
    await repo.add(makeExpense(id: 'new', date: DateTime(2026, 12, 5)));
    await settle();
    await repo.update(makeExpense(id: 'old', date: DateTime(2026, 12, 9)));
    await settle();
    await repo.delete('new');
    await settle();
    await sub.cancel();

    expect(emissions.first, isEmpty);
    expect(emissions.any((l) => l.join() == 'newold'), isTrue);
    expect(emissions.any((l) => l.join() == 'oldnew'), isTrue);
    expect(emissions.last, ['old']);
    expect((await repo.getById('old'))!.date, DateTime(2026, 12, 9));
    expect(await repo.getById('new'), isNull);
  });

  test(
    'sync pushes after local write and failures never break the write',
    () async {
      final ok = RecordingSync();
      final repo = ExpenseRepositoryImpl(ExpenseLocalDataSource(box), ok);
      await repo.add(makeExpense(id: 'a'));
      await repo.delete('a');
      await Future<void>.delayed(Duration.zero);
      expect(ok.pushed, ['put:a', 'delete:a']);

      final failing = ExpenseRepositoryImpl(
        ExpenseLocalDataSource(box),
        RecordingSync(fail: true),
      );
      await failing.add(makeExpense(id: 'b'));
      await Future<void>.delayed(Duration.zero);
      expect(await failing.getById('b'), isNotNull);
    },
  );
}
