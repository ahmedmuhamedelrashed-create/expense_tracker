import 'package:hive_ce/hive.dart';

import '../../../../core/utils/watch_stream.dart';
import '../../domain/entities/expense.dart';
import '../models/expense_model.dart';

class ExpenseLocalDataSource {
  ExpenseLocalDataSource(this._box);

  static const boxName = 'expenses';

  /// Key = expense id, value = map from [ExpenseMapper.toMap].
  final Box<Map<dynamic, dynamic>> _box;

  List<Expense> _readAll() {
    final list = _box.values.map(expenseFromMap).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  // box.watch() fires on every put/delete, which is what keeps the list,
  // stats and budget screens in sync without manual refreshes.
  Stream<List<Expense>> watchAll() => watchValue(_readAll, _box.watch);

  Expense? getById(String id) {
    final map = _box.get(id);
    return map == null ? null : expenseFromMap(map);
  }

  Future<void> put(Expense expense) => _box.put(expense.id, expense.toMap());

  Future<void> delete(String id) => _box.delete(id);
}
