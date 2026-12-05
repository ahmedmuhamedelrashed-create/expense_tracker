import 'package:intl/intl.dart';

import '../../../core/utils/money.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/budget_status.dart';

/// Text for warning/exceeded levels; null for the others. Shared by the
/// in-list banner and the one-off snackbar so they never disagree.
String? budgetAlertMessage(
  AppLocalizations l10n,
  BudgetStatus status,
  String locale,
) {
  String money(int minor) =>
      formatMoney(minor, locale: locale, symbol: l10n.currencySymbol);
  switch (status.level) {
    case BudgetLevel.warning:
      return l10n.budgetWarningAlert(
        percentLabel(status.ratio, locale),
        money(status.remainingMinor),
      );
    case BudgetLevel.exceeded:
      return l10n.budgetExceededAlert(money(-status.remainingMinor));
    case BudgetLevel.notSet:
    case BudgetLevel.safe:
      return null;
  }
}

String percentLabel(double ratio, String locale) =>
    NumberFormat.percentPattern(locale).format(ratio);
