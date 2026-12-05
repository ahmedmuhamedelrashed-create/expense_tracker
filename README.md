# Expense Tracker (Flutter practice app 2/8)

Add/edit/delete expenses, 9 categories, monthly charts and statistics, a monthly budget with warning/exceeded alerts. Offline only (Hive), Arabic/English with RTL, light/dark/system theme.

Stack: Flutter + Dart, flutter_bloc, get_it, go_router, Dio (optional sync only), hive_ce, fl_chart, Material 3.

## Run
```
flutter pub get
flutter run
flutter analyze && flutter test
```
`flutter gen-l10n` regenerates `lib/l10n/app_localizations*.dart` from `lib/l10n/*.arb` (also runs on build). Built and tested on Flutter 3.50.1 / Dart 3.14, which ships Material as `package:material_ui`. On an older Flutter, replace `package:material_ui/material_ui.dart` with `package:flutter/material.dart` (find/replace) and drop the `material_ui` dependency and use `GlobalMaterialLocalizations.delegates` from flutter_localizations.

Optional sync: `flutter run --dart-define=SYNC_BASE_URL=https://your.api` (see docs/05-optional-sync.md). Default is fully offline.

## Docs
1. docs/01-architecture.md
2. docs/02-storage.md
3. docs/03-charts.md
4. docs/04-budget-alerts.md
5. docs/05-optional-sync.md
6. docs/06-data-flow.md

## Layout
```
lib/core/{di,router,theme,utils,widgets,sync}
lib/features/expenses/{domain,data,presentation}
lib/features/budget/{domain,data,presentation}
lib/features/stats/{domain,presentation}
lib/features/settings/{data,presentation}
lib/l10n  test/
```
