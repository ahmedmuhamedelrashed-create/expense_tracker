import 'entities/expense.dart';

abstract interface class ExpenseRepository {
  /// Emits the current list immediately, then again after every write.
  /// Sorted newest first.
  Stream<List<Expense>> watchAll();

  Future<Expense?> getById(String id);
  Future<void> add(Expense expense);
  Future<void> update(Expense expense);
  Future<void> delete(String id);
}
