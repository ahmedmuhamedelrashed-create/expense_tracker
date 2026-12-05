// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Expense Tracker';

  @override
  String get tabExpenses => 'Expenses';

  @override
  String get tabStats => 'Statistics';

  @override
  String get tabBudget => 'Budget';

  @override
  String get tabSettings => 'Settings';

  @override
  String get addExpense => 'Add expense';

  @override
  String get editExpense => 'Edit expense';

  @override
  String get fieldTitle => 'Title';

  @override
  String get fieldAmount => 'Amount';

  @override
  String get fieldCategory => 'Category';

  @override
  String get fieldDate => 'Date';

  @override
  String get fieldNote => 'Note (optional)';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get cancel => 'Cancel';

  @override
  String get undo => 'Undo';

  @override
  String get retry => 'Retry';

  @override
  String get expenseDeleted => 'Expense deleted';

  @override
  String get deleteConfirmTitle => 'Delete this expense?';

  @override
  String get noExpenses => 'No expenses this month';

  @override
  String get noExpensesHint => 'Tap + to add your first one.';

  @override
  String get filterAll => 'All';

  @override
  String get monthTotal => 'Total';

  @override
  String get errorGeneric => 'Something went wrong';

  @override
  String get expenseNotFound => 'Expense not found';

  @override
  String get validationRequired => 'Required';

  @override
  String get validationAmount => 'Enter a valid amount, e.g. 12.50';

  @override
  String get categoryFood => 'Food';

  @override
  String get categoryTransport => 'Transport';

  @override
  String get categoryHousing => 'Housing';

  @override
  String get categoryBills => 'Bills';

  @override
  String get categoryHealth => 'Health';

  @override
  String get categoryShopping => 'Shopping';

  @override
  String get categoryEntertainment => 'Entertainment';

  @override
  String get categoryEducation => 'Education';

  @override
  String get categoryOther => 'Other';

  @override
  String get statsByCategory => 'By category';

  @override
  String get statsDaily => 'Daily spending';

  @override
  String get statsHistory => 'Last 6 months';

  @override
  String get statsNoData => 'No data for this month';

  @override
  String statsVsPrevious(String percent) {
    return '$percent vs last month';
  }

  @override
  String get budgetTitle => 'Monthly budget';

  @override
  String get budgetNotSet => 'No budget set';

  @override
  String get budgetNotSetHint =>
      'Set a monthly limit to get alerts as you approach it.';

  @override
  String get budgetSet => 'Set budget';

  @override
  String get budgetEdit => 'Change budget';

  @override
  String get budgetClear => 'Remove budget';

  @override
  String get budgetSpent => 'Spent';

  @override
  String get budgetRemaining => 'Remaining';

  @override
  String get budgetOver => 'Over budget by';

  @override
  String budgetUsed(String percent) {
    return '$percent of budget used';
  }

  @override
  String budgetWarningAlert(String percent, String remaining) {
    return 'You have used $percent of your monthly budget. $remaining left.';
  }

  @override
  String budgetExceededAlert(String amount) {
    return 'You are over your monthly budget by $amount.';
  }

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get currencySymbol => 'EGP';
}
