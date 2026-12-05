import 'package:bloc_test/bloc_test.dart';
import 'package:expense_tracker/features/expenses/domain/entities/expense_category.dart';
import 'package:expense_tracker/features/expenses/presentation/bloc/expense_form_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uuid/uuid.dart';

import '../../support/fakes.dart';

void main() {
  test('submit without initial adds a new expense', () async {
    final repo = FakeExpenseRepository();
    final cubit = ExpenseFormCubit(repo, const Uuid());
    await cubit.submit(
      title: 'Taxi',
      amountMinor: 2500,
      category: ExpenseCategory.transport,
      date: DateTime(2026, 12, 2),
      note: '',
    );
    expect(cubit.state.status, ExpenseFormStatus.saved);
    final all = await repo.watchAll().first;
    expect(all.single.title, 'Taxi');
    expect(all.single.id, isNotEmpty);
  });

  test('load then submit updates the same id', () async {
    final repo = FakeExpenseRepository([makeExpense(id: 'x')]);
    final cubit = ExpenseFormCubit(repo, const Uuid());
    await cubit.load('x');
    expect(cubit.state.initial?.id, 'x');

    await cubit.submit(
      title: 'Edited',
      amountMinor: 1,
      category: ExpenseCategory.other,
      date: DateTime(2026, 12, 3),
      note: 'n',
    );
    final all = await repo.watchAll().first;
    expect(all.length, 1);
    expect(all.single.title, 'Edited');
    expect(all.single.id, 'x');
  });

  blocTest<ExpenseFormCubit, ExpenseFormState>(
    'unknown id reports notFound',
    build: () => ExpenseFormCubit(FakeExpenseRepository(), const Uuid()),
    act: (c) => c.load('missing'),
    expect: () => const [
      ExpenseFormState(status: ExpenseFormStatus.loading),
      ExpenseFormState(status: ExpenseFormStatus.notFound),
    ],
  );
}
