import 'package:hive_ce/hive.dart';

import '../../../core/utils/watch_stream.dart';
import '../domain/budget_repository.dart';

class BudgetRepositoryImpl implements BudgetRepository {
  BudgetRepositoryImpl(this._box);

  static const boxName = 'budget';
  static const _key = 'monthly';

  final Box<int> _box;

  @override
  Stream<int?> watchMonthlyBudget() =>
      watchValue(() => _box.get(_key), () => _box.watch(key: _key));

  @override
  Future<void> setMonthlyBudget(int amountMinor) => _box.put(_key, amountMinor);

  @override
  Future<void> clearMonthlyBudget() => _box.delete(_key);
}
