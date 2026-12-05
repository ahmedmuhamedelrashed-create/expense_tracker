import 'package:expense_tracker/features/expenses/domain/entities/expense_category.dart';
import 'package:expense_tracker/features/stats/domain/monthly_stats.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';

void main() {
  final december = DateTime(2026, 12);

  test('totals, categories (largest first) and daily buckets', () {
    final stats = computeMonthlyStats([
      makeExpense(id: '1', amountMinor: 500, date: DateTime(2026, 12, 1)),
      makeExpense(
        id: '2',
        amountMinor: 2000,
        category: ExpenseCategory.bills,
        date: DateTime(2026, 12, 1),
      ),
      makeExpense(id: '3', amountMinor: 700, date: DateTime(2026, 12, 31)),
      makeExpense(id: '4', amountMinor: 9999, date: DateTime(2026, 11, 30)),
    ], december);

    expect(stats.totalMinor, 3200);
    expect(stats.byCategory.map((e) => e.key), [
      ExpenseCategory.bills,
      ExpenseCategory.food,
    ]);
    expect(stats.byCategory.first.value, 2000);
    expect(stats.dailyMinor.length, 31);
    expect(stats.dailyMinor[0], 2500);
    expect(stats.dailyMinor[30], 700);
    expect(stats.previousMonthMinor, 9999);
  });

  test('history has 6 months ending at the selected month, zeros included', () {
    final stats = computeMonthlyStats([
      makeExpense(amountMinor: 100, date: DateTime(2026, 7, 5)),
      makeExpense(id: '2', amountMinor: 300, date: DateTime(2026, 12, 5)),
    ], december);

    expect(stats.history.map((m) => m.month.month), [7, 8, 9, 10, 11, 12]);
    expect(stats.history.map((m) => m.totalMinor), [100, 0, 0, 0, 0, 300]);
  });

  test('history crosses the year boundary', () {
    final stats = computeMonthlyStats([], DateTime(2027, 2));
    expect(stats.history.first.month, DateTime(2026, 9));
    expect(stats.isEmpty, isTrue);
  });

  test('changeVsPrevious is null without a previous month', () {
    final none = computeMonthlyStats([makeExpense()], december);
    expect(none.changeVsPrevious, isNull);

    final stats = computeMonthlyStats([
      makeExpense(amountMinor: 1500, date: DateTime(2026, 12, 2)),
      makeExpense(id: '2', amountMinor: 1000, date: DateTime(2026, 11, 2)),
    ], december);
    expect(stats.changeVsPrevious, closeTo(0.5, 1e-9));
  });

  test('leap February has 29 daily buckets', () {
    expect(computeMonthlyStats([], DateTime(2028, 2)).dailyMinor.length, 29);
  });
}
