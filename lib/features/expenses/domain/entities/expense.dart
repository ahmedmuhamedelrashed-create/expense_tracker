import 'package:equatable/equatable.dart';

import 'expense_category.dart';

class Expense extends Equatable {
  const Expense({
    required this.id,
    required this.title,
    required this.amountMinor,
    required this.category,
    required this.date,
    this.note = '',
  });

  final String id;
  final String title;

  /// Integer minor units, always > 0.
  final int amountMinor;
  final ExpenseCategory category;
  final DateTime date;
  final String note;

  Expense copyWith({
    String? title,
    int? amountMinor,
    ExpenseCategory? category,
    DateTime? date,
    String? note,
  }) {
    return Expense(
      id: id,
      title: title ?? this.title,
      amountMinor: amountMinor ?? this.amountMinor,
      category: category ?? this.category,
      date: date ?? this.date,
      note: note ?? this.note,
    );
  }

  @override
  List<Object?> get props => [id, title, amountMinor, category, date, note];
}
