import 'dart:async';

import 'package:expense_tracker/core/utils/watch_stream.dart';
import 'package:expense_tracker/core/sync/remote_sync_service.dart';
import 'package:expense_tracker/features/budget/domain/budget_repository.dart';
import 'package:expense_tracker/features/expenses/domain/entities/expense.dart';
import 'package:expense_tracker/features/expenses/domain/entities/expense_category.dart';
import 'package:expense_tracker/features/expenses/domain/expense_repository.dart';

Expense makeExpense({
  String id = 'e1',
  int amountMinor = 1000,
  ExpenseCategory category = ExpenseCategory.food,
  DateTime? date,
  String title = 'Lunch',
}) {
  return Expense(
    id: id,
    title: title,
    amountMinor: amountMinor,
    category: category,
    date: date ?? DateTime(2026, 12, 3),
  );
}

/// In-memory repository with the same "emit current, then on change"
/// contract as the Hive-backed one.
class FakeExpenseRepository implements ExpenseRepository {
  FakeExpenseRepository([List<Expense> seed = const []]) {
    for (final e in seed) {
      _items[e.id] = e;
    }
  }

  final _items = <String, Expense>{};
  final _changes = StreamController<void>.broadcast();

  List<Expense> get _sorted =>
      _items.values.toList()..sort((a, b) => b.date.compareTo(a.date));

  @override
  Stream<List<Expense>> watchAll() =>
      watchValue(() => _sorted, () => _changes.stream);

  @override
  Future<Expense?> getById(String id) async => _items[id];

  @override
  Future<void> add(Expense expense) async {
    _items[expense.id] = expense;
    _changes.add(null);
  }

  @override
  Future<void> update(Expense expense) => add(expense);

  @override
  Future<void> delete(String id) async {
    _items.remove(id);
    _changes.add(null);
  }
}

class FakeBudgetRepository implements BudgetRepository {
  FakeBudgetRepository([this._value]);

  int? _value;
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<int?> watchMonthlyBudget() =>
      watchValue(() => _value, () => _changes.stream);

  @override
  Future<void> setMonthlyBudget(int amountMinor) async {
    _value = amountMinor;
    _changes.add(null);
  }

  @override
  Future<void> clearMonthlyBudget() async {
    _value = null;
    _changes.add(null);
  }
}

class RecordingSync implements RemoteSyncService {
  RecordingSync({this.fail = false});

  final bool fail;
  final pushed = <String>[];

  @override
  bool get enabled => true;

  @override
  Future<void> pushExpense(Map<String, dynamic> expense) async {
    if (fail) throw Exception('offline');
    pushed.add('put:${expense['id']}');
  }

  @override
  Future<void> pushDelete(String id) async {
    if (fail) throw Exception('offline');
    pushed.add('delete:$id');
  }
}
