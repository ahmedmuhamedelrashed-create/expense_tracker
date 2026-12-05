import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'money.dart';

extension BuildContextX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
  String get languageCode => Localizations.localeOf(this).languageCode;

  /// Formats minor units with the active locale and the localised symbol.
  String money(int minor) =>
      formatMoney(minor, locale: languageCode, symbol: l10n.currencySymbol);
}
