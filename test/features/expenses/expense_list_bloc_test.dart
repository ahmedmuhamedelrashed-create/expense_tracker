import 'package:bloc_test/bloc_test.dart';
import 'package:expense_tracker/features/expenses/domain/entities/expense_category.dart';
import 'package:expense_tracker/features/expenses/presentation/bloc/expense_list_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';

void main() {
  final now = DateTime(2026, 12, 3);
  final dec = makeExpense(id: 'dec', amountMinor: 1000);
  final decBills = makeExpense(
    id: 'bills',
    amountMinor: 4000,
    category: ExpenseCategory.bills,
  );
  final nov = makeExpense(id: 'nov', date: DateTime(2026, 11, 20));

  ExpenseListBloc build() =>
      ExpenseListBloc(FakeExpenseRepository([dec, decBills, nov]), () => now);

  test('starts on the current month and loads from the repository', () async {
    final bloc = build()..add(const ExpenseListStarted());
    await bloc.stream.firstWhere((s) => s.status == ExpenseListStatus.loaded);

    expect(bloc.state.month, DateTime(2026, 12));
    expect(bloc.state.visible.map((e) => e.id), containsAll(['dec', 'bills']));
    expect(bloc.state.visible.length, 2);
    expect(bloc.state.visibleTotalMinor, 5000);
    await bloc.close();
  });

  test('month and category filters are applied without reloading', () async {
    final bloc = build()..add(const ExpenseListStarted());
    await bloc.stream.firstWhere((s) => s.status == ExpenseListStatus.loaded);

    bloc.add(ExpenseListMonthChanged(DateTime(2026, 11, 15)));
    await bloc.stream.firstWhere((s) => s.month == DateTime(2026, 11));
    expect(bloc.state.visible.map((e) => e.id), ['nov']);

    bloc.add(ExpenseListMonthChanged(DateTime(2026, 12)));
    bloc.add(const ExpenseListCategoryFilterChanged(ExpenseCategory.bills));
    await bloc.stream.firstWhere(
      (s) => s.categoryFilter == ExpenseCategory.bills && s.month.month == 12,
    );
    expect(bloc.state.visible.map((e) => e.id), ['bills']);

    bloc.add(const ExpenseListCategoryFilterChanged(null));
    await bloc.stream.firstWhere((s) => s.categoryFilter == null);
    expect(bloc.state.visible.length, 2);
    await bloc.close();
  });

  test('delete removes the expense and undo restores it', () async {
    final bloc = build()..add(const ExpenseListStarted());
    await bloc.stream.firstWhere((s) => s.status == ExpenseListStatus.loaded);

    final deleted = bloc.stream.firstWhere((s) => !s.all.contains(dec));
    bloc.add(ExpenseDeleted(dec));
    await deleted;

    final restored = bloc.stream.firstWhere((s) => s.all.contains(dec));
    bloc.add(ExpenseDeleteUndone(dec));
    await restored;
    expect(bloc.state.all.length, 3);
    await bloc.close();
  });

  blocTest<ExpenseListBloc, ExpenseListState>(
    'month change alone emits a new month',
    build: build,
    act: (b) => b.add(ExpenseListMonthChanged(DateTime(2026, 10, 9))),
    expect: () => [ExpenseListState(month: DateTime(2026, 10))],
  );
}
