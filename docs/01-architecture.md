# Architecture

Feature-first, three layers per feature: `domain` (entities, repository interfaces, pure logic, no Flutter imports), `data` (Hive, repository implementations), `presentation` (blocs, pages, widgets). `stats` has no data layer: it derives everything from the expense repository. Dependencies point inward: presentation -> domain <- data.

## Rules used here
- Pure rules live in domain as plain functions so they test without Flutter: `evaluateBudget` (lib/features/budget/domain/budget_status.dart), `computeMonthlyStats` (lib/features/stats/domain/monthly_stats.dart).
- Repositories expose `Stream`s (`watchAll`, `watchMonthlyBudget`). Blocs subscribe with `emit.forEach`. A write anywhere updates every screen; there is no manual refresh.
- Blocs: `ExpenseListBloc`, `StatsBloc`, `BudgetBloc` (events, sealed classes). Cubits where there is no event ceremony worth having: `ExpenseFormCubit`, `SettingsCubit`.
- No cross-bloc calls. Blocs share state only through repositories.
- get_it (lib/core/di/injector.dart): repositories and data sources are lazy singletons, blocs/cubits are factories. The three long-lived blocs are created once in `ExpenseTrackerApp` (lib/app.dart); the form cubit is created per route in lib/core/router/app_router.dart.
- go_router: `StatefulShellRoute.indexedStack` for the four tabs; `/expense/new` and `/expense/:id` sit above the tabs.
- Money is `int` minor units everywhere (lib/core/utils/money.dart). Months are `DateTime(year, month)` (lib/core/utils/month.dart). "Now" is injected as `Now` so tests pin the date.
- Localisation: gen-l10n, ARB files in lib/l10n, language switch in SettingsCubit (persisted), `MaterialApp.locale` follows it so RTL flips automatically. Directional padding uses `EdgeInsetsDirectional`/`AlignmentDirectional`.
