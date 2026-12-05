import 'dart:async';

import '../../../../core/sync/remote_sync_service.dart';
import '../../domain/entities/expense.dart';
import '../../domain/expense_repository.dart';
import '../datasources/expense_local_data_source.dart';
import '../models/expense_model.dart';

class ExpenseRepositoryImpl implements ExpenseRepository {
  ExpenseRepositoryImpl(this._local, this._sync);

  final ExpenseLocalDataSource _local;
  final RemoteSyncService _sync;

  @override
  Stream<List<Expense>> watchAll() => _local.watchAll();

  @override
  Future<Expense?> getById(String id) async => _local.getById(id);

  @override
  Future<void> add(Expense expense) => _write(expense);

  @override
  Future<void> update(Expense expense) => _write(expense);

  Future<void> _write(Expense expense) async {
    await _local.put(expense);
    if (_sync.enabled) {
      unawaited(_guard(() => _sync.pushExpense(expense.toMap())));
    }
  }

  @override
  Future<void> delete(String id) async {
    await _local.delete(id);
    if (_sync.enabled) unawaited(_guard(() => _sync.pushDelete(id)));
  }

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      // Local storage is the source of truth; a failed push is retried
      // by a future sync implementation, not surfaced to the user.
    }
  }
}
