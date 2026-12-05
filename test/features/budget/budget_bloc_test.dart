import 'package:expense_tracker/features/budget/domain/budget_status.dart';
import 'package:expense_tracker/features/budget/presentation/bloc/budget_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';

void main() {
  final now = DateTime(2026, 12, 3);

  test('spent counts only the current month; level follows spending', () async {
    final expenses = FakeExpenseRepository([
      makeExpense(id: 'a', amountMinor: 3000),
      makeExpense(id: 'old', amountMinor: 99999, date: DateTime(2026, 11, 3)),
    ]);
    final bloc = BudgetBloc(FakeBudgetRepository(10000), expenses, () => now)
      ..add(const BudgetStarted());

    await bloc.stream.firstWhere((s) => s.loaded && s.budgetMinor == 10000);
    expect(bloc.state.spentMinor, 3000);
    expect(bloc.state.status.level, BudgetLevel.safe);

    final warned = bloc.stream.firstWhere((s) => s.spentMinor == 8500);
    await expenses.add(makeExpense(id: 'b', amountMinor: 5500));
    await warned;
    expect(bloc.state.status.level, BudgetLevel.warning);

    final exceeded = bloc.stream.firstWhere((s) => s.spentMinor == 10500);
    await expenses.add(makeExpense(id: 'c', amountMinor: 2000));
    await exceeded;
    expect(bloc.state.status.level, BudgetLevel.exceeded);
    await bloc.close();
  });

  test('set and clear budget go through the repository stream', () async {
    final bloc = BudgetBloc(
      FakeBudgetRepository(),
      FakeExpenseRepository(),
      () => now,
    )..add(const BudgetStarted());
    await bloc.stream.firstWhere((s) => s.loaded);
    expect(bloc.state.status.level, BudgetLevel.notSet);

    final set = bloc.stream.firstWhere((s) => s.budgetMinor == 50000);
    bloc.add(const BudgetAmountSet(50000));
    await set;
    expect(bloc.state.status.level, BudgetLevel.safe);

    final cleared = bloc.stream.firstWhere((s) => s.budgetMinor == null);
    bloc.add(const BudgetCleared());
    await cleared;
    expect(bloc.state.status.level, BudgetLevel.notSet);
    await bloc.close();
  });
}
