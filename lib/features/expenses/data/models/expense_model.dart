import '../../domain/entities/expense.dart';
import '../../domain/entities/expense_category.dart';

/// Map <-> entity conversion. Hive stores plain maps, so there is no
/// code generation or TypeAdapter to maintain.
extension ExpenseMapper on Expense {
  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'amountMinor': amountMinor,
    'category': category.name,
    'date': date.millisecondsSinceEpoch,
    'note': note,
  };
}

Expense expenseFromMap(Map<dynamic, dynamic> map) {
  return Expense(
    id: map['id'] as String,
    title: map['title'] as String,
    amountMinor: map['amountMinor'] as int,
    // Unknown names (e.g. written by a newer app version) fall back to other.
    category: ExpenseCategory.values.firstWhere(
      (c) => c.name == map['category'],
      orElse: () => ExpenseCategory.other,
    ),
    date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
    note: (map['note'] as String?) ?? '',
  );
}
