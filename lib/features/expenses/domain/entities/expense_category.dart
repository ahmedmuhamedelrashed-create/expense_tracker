/// Fixed set of categories. A closed enum keeps charts, colours and
/// localisation exhaustive (the compiler flags any missing switch case).
/// Persisted by [name], so never rename a value without a migration.
enum ExpenseCategory {
  food,
  transport,
  housing,
  bills,
  health,
  shopping,
  entertainment,
  education,
  other,
}
