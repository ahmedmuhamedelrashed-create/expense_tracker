# Data flow per feature

**List / add / edit / delete**
`ExpenseListPage` -> `ExpenseListBloc` (started in app.dart) <- `ExpenseRepository.watchAll()` <- Hive `box.watch`.
- Add/edit: FAB or tile tap -> `/expense/new` or `/expense/:id` -> `ExpenseFormCubit` (`load(id)` for edit) -> form validates (`parseAmountToMinor`) -> `submit` -> `repository.add|update` -> Hive put -> box event -> every subscribed bloc re-emits.
- Delete: swipe -> `ExpenseDeleted` -> `repository.delete`; snackbar Undo -> `ExpenseDeleteUndone` -> `repository.add` with the same id.
- Month and category filter are events that only change state; `visible` is a getter over `all`.

**Categories**
Enum in domain; icon/colour/label in `category_ui.dart` (presentation). Filter chips send `ExpenseListCategoryFilterChanged`.

**Statistics**
Same stream -> `StatsBloc` -> `computeMonthlyStats` -> `StatsPage` -> three chart widgets. Month arrows send `StatsMonthChanged`.

**Budget**
`BudgetPage` -> `BudgetAmountSet/Cleared` -> `BudgetRepository` -> Hive -> `watchMonthlyBudget` -> `BudgetBloc` (also fed by expenses) -> `BudgetState.status` -> progress card, banner, snackbar listener.

**Settings**
`SettingsPage` -> `SettingsCubit.setLanguage/setThemeMode` -> Hive `settings` box + new state -> `MaterialApp.router` rebuilds with new locale/theme.
