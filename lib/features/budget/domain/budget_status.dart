import 'package:equatable/equatable.dart';

enum BudgetLevel { notSet, safe, warning, exceeded }

/// Spending at or above this share of the budget triggers the warning level.
const double kBudgetWarningThreshold = 0.8;

class BudgetStatus extends Equatable {
  const BudgetStatus({
    required this.budgetMinor,
    required this.spentMinor,
    required this.level,
  });

  final int? budgetMinor;
  final int spentMinor;
  final BudgetLevel level;

  /// 0.0 when no budget is set; may exceed 1.0 when overspent.
  double get ratio {
    final budget = budgetMinor;
    if (budget == null || budget == 0) return 0;
    return spentMinor / budget;
  }

  /// Negative when overspent.
  int get remainingMinor => (budgetMinor ?? 0) - spentMinor;

  @override
  List<Object?> get props => [budgetMinor, spentMinor, level];
}

/// Pure function, the single place that decides alert levels.
/// Integer comparison (`spent * 10 >= budget * 8`) would avoid doubles, but
/// the ratio is needed for the progress bar anyway, so both share it.
BudgetStatus evaluateBudget({
  required int? budgetMinor,
  required int spentMinor,
  double warningThreshold = kBudgetWarningThreshold,
}) {
  if (budgetMinor == null || budgetMinor <= 0) {
    return BudgetStatus(
      budgetMinor: null,
      spentMinor: spentMinor,
      level: BudgetLevel.notSet,
    );
  }
  final ratio = spentMinor / budgetMinor;
  final level = ratio > 1
      ? BudgetLevel.exceeded
      : ratio >= warningThreshold
      ? BudgetLevel.warning
      : BudgetLevel.safe;
  return BudgetStatus(
    budgetMinor: budgetMinor,
    spentMinor: spentMinor,
    level: level,
  );
}
