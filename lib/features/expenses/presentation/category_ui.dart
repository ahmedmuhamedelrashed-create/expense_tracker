import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/entities/expense_category.dart';

/// Presentation-only data for [ExpenseCategory]; kept out of the domain
/// enum so the domain layer has no Flutter imports.
extension ExpenseCategoryUi on ExpenseCategory {
  IconData get icon => switch (this) {
    ExpenseCategory.food => Icons.restaurant,
    ExpenseCategory.transport => Icons.directions_bus,
    ExpenseCategory.housing => Icons.home,
    ExpenseCategory.bills => Icons.receipt_long,
    ExpenseCategory.health => Icons.favorite,
    ExpenseCategory.shopping => Icons.shopping_bag,
    ExpenseCategory.entertainment => Icons.movie,
    ExpenseCategory.education => Icons.school,
    ExpenseCategory.other => Icons.category,
  };

  Color get color => switch (this) {
    ExpenseCategory.food => const Color(0xFFEF6C00),
    ExpenseCategory.transport => const Color(0xFF1E88E5),
    ExpenseCategory.housing => const Color(0xFF6D4C41),
    ExpenseCategory.bills => const Color(0xFF8E24AA),
    ExpenseCategory.health => const Color(0xFFE53935),
    ExpenseCategory.shopping => const Color(0xFFD81B60),
    ExpenseCategory.entertainment => const Color(0xFF00897B),
    ExpenseCategory.education => const Color(0xFF3949AB),
    ExpenseCategory.other => const Color(0xFF757575),
  };

  String label(AppLocalizations l10n) => switch (this) {
    ExpenseCategory.food => l10n.categoryFood,
    ExpenseCategory.transport => l10n.categoryTransport,
    ExpenseCategory.housing => l10n.categoryHousing,
    ExpenseCategory.bills => l10n.categoryBills,
    ExpenseCategory.health => l10n.categoryHealth,
    ExpenseCategory.shopping => l10n.categoryShopping,
    ExpenseCategory.entertainment => l10n.categoryEntertainment,
    ExpenseCategory.education => l10n.categoryEducation,
    ExpenseCategory.other => l10n.categoryOther,
  };
}
