abstract interface class BudgetRepository {
  /// Monthly budget in minor units, or null when not set.
  /// Emits the current value immediately, then on every change.
  Stream<int?> watchMonthlyBudget();
  Future<void> setMonthlyBudget(int amountMinor);
  Future<void> clearMonthlyBudget();
}
