import 'package:expense_tracker/features/budget/domain/budget_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  BudgetLevel levelFor(int? budget, int spent) =>
      evaluateBudget(budgetMinor: budget, spentMinor: spent).level;

  test('not set when budget is null or zero', () {
    expect(levelFor(null, 500), BudgetLevel.notSet);
    expect(levelFor(0, 500), BudgetLevel.notSet);
  });

  test('safe below 80 percent', () {
    expect(levelFor(10000, 0), BudgetLevel.safe);
    expect(levelFor(10000, 7999), BudgetLevel.safe);
  });

  test('warning from exactly 80 percent up to and including 100 percent', () {
    expect(levelFor(10000, 8000), BudgetLevel.warning);
    expect(levelFor(10000, 10000), BudgetLevel.warning);
  });

  test('exceeded only strictly above the budget', () {
    expect(levelFor(10000, 10001), BudgetLevel.exceeded);
  });

  test('remaining is negative when overspent and ratio can pass 1', () {
    final s = evaluateBudget(budgetMinor: 10000, spentMinor: 12500);
    expect(s.remainingMinor, -2500);
    expect(s.ratio, 1.25);
  });
}
