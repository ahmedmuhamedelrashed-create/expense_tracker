import 'package:equatable/equatable.dart';

import '../../../core/utils/month.dart';
import '../../expenses/domain/entities/expense.dart';
import '../../expenses/domain/entities/expense_category.dart';

class MonthTotal extends Equatable {
  const MonthTotal(this.month, this.totalMinor);
  final DateTime month;
  final int totalMinor;

  @override
  List<Object?> get props => [month, totalMinor];
}

class MonthlyStats extends Equatable {
  const MonthlyStats({
    required this.month,
    required this.totalMinor,
    required this.byCategory,
    required this.dailyMinor,
    required this.history,
    required this.previousMonthMinor,
  });

  final DateTime month;
  final int totalMinor;

  /// Only categories with spending, largest first.
  final List<MapEntry<ExpenseCategory, int>> byCategory;

  /// Index 0 = day 1. Length = days in the month.
  final List<int> dailyMinor;

  /// Oldest first, ends with [month].
  final List<MonthTotal> history;
  final int previousMonthMinor;

  bool get isEmpty => totalMinor == 0;

  /// Null when there is nothing to compare against.
  double? get changeVsPrevious => previousMonthMinor == 0
      ? null
      : (totalMinor - previousMonthMinor) / previousMonthMinor;

  @override
  List<Object?> get props => [
    month,
    totalMinor,
    byCategory,
    dailyMinor,
    history,
    previousMonthMinor,
  ];
}

MonthlyStats computeMonthlyStats(
  List<Expense> expenses,
  DateTime month, {
  int historyLength = 6,
}) {
  final target = monthOf(month);
  final daily = List<int>.filled(daysInMonth(target), 0);
  final categories = <ExpenseCategory, int>{};
  final perMonth = <DateTime, int>{};

  for (final e in expenses) {
    final m = monthOf(e.date);
    perMonth[m] = (perMonth[m] ?? 0) + e.amountMinor;
    if (m == target) {
      daily[e.date.day - 1] += e.amountMinor;
      categories[e.category] = (categories[e.category] ?? 0) + e.amountMinor;
    }
  }

  final byCategory = categories.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));

  final history = [
    for (var i = historyLength - 1; i >= 0; i--)
      MonthTotal(addMonths(target, -i), perMonth[addMonths(target, -i)] ?? 0),
  ];

  return MonthlyStats(
    month: target,
    totalMinor: perMonth[target] ?? 0,
    byCategory: byCategory,
    dailyMinor: daily,
    history: history,
    previousMonthMinor: perMonth[addMonths(target, -1)] ?? 0,
  );
}
