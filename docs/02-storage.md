# Storage layer

hive_ce, three boxes opened in `openBoxes()` before `runApp`:
- `expenses`: `Box<Map>`, key = expense id, value = `Expense.toMap()` (lib/features/expenses/data/models/expense_model.dart). No TypeAdapters or codegen. Dates are epoch millis, category is `enum.name`; unknown names decode to `other`. Do not rename enum values without a migration.
- `budget`: `Box<int>`, key `monthly`, minor units; absent = no budget.
- `settings`: `Box<String>`, keys `language`, `theme`.

`ExpenseLocalDataSource` (lib/features/expenses/data/datasources) reads synchronously from the opened box; only writes are async. `watchAll()` is built with `watchValue` (lib/core/utils/watch_stream.dart): emit current value on listen, then re-read on every `box.watch()` event. It subscribes to changes in the same step as the first emission; a naive `async*` with `yield` then `await for` loses a write that lands between the two (covered by test/core/watch_stream_test.dart, found by a failing bloc test).

Why Hive over Drift here: one table, no queries beyond "all, newest first", filtering by month happens in memory. Move to Drift (SQL month range queries, indexes) when the data set stops fitting comfortably in memory; only `ExpenseLocalDataSource` and the repository implementation change.
