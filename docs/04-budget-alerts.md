# Budget and alert logic

One global monthly budget (minor units) applied to the current calendar month.

`evaluateBudget` (lib/features/budget/domain/budget_status.dart):
- no budget or 0 -> `notSet`
- spent/budget < 0.8 -> `safe` (`kBudgetWarningThreshold`)
- 0.8 <= ratio <= 1.0 -> `warning` (exactly 100% is still warning)
- ratio > 1.0 -> `exceeded`

`BudgetBloc` merges two streams in one handler (`Future.wait` of two `emit.forEach`): the budget amount and the expense list. Spent = sum of expenses in the current month, `now` read on each expense emission (a month rollover while the app stays open is picked up on the next write or restart).

Two alert surfaces, same text from `budgetAlertMessage`:
1. `BudgetBanner` on the expenses tab: always visible while level is warning/exceeded.
2. `BudgetAlertListener` wraps the tab shell: a `BlocListener` whose `listenWhen` fires only when the level rises into warning/exceeded, so one snackbar per escalation, not per rebuild. It also fires once on app start if already over (the previous state is the empty initial one); that is intended.

Not implemented: OS push/local notifications. They would hook in at the same `listenWhen` point.
