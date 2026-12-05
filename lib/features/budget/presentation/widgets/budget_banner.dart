import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/context_ext.dart';
import '../../domain/budget_status.dart';
import '../bloc/budget_bloc.dart';
import '../budget_messages.dart';

/// Always-visible banner while spending is in the warning/exceeded range.
class BudgetBanner extends StatelessWidget {
  const BudgetBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final status = context.select((BudgetBloc b) => b.state.status);
    final message = budgetAlertMessage(
      context.l10n,
      status,
      context.languageCode,
    );
    if (message == null) return const SizedBox.shrink();

    final scheme = Theme.of(context).colorScheme;
    final exceeded = status.level == BudgetLevel.exceeded;
    return Card(
      color: exceeded ? scheme.errorContainer : scheme.tertiaryContainer,
      child: ListTile(
        leading: Icon(
          exceeded ? Icons.error_outline : Icons.warning_amber_rounded,
          color: exceeded
              ? scheme.onErrorContainer
              : scheme.onTertiaryContainer,
        ),
        title: Text(message),
        dense: true,
      ),
    );
  }
}
