import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/context_ext.dart';
import '../../domain/budget_status.dart';
import '../bloc/budget_bloc.dart';
import '../budget_messages.dart';

/// Shows a snackbar once each time the budget level escalates to warning
/// or exceeded. Wrap the app shell with it so it works on every tab.
class BudgetAlertListener extends StatelessWidget {
  const BudgetAlertListener({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<BudgetBloc, BudgetState>(
      listenWhen: (prev, curr) {
        final level = curr.status.level;
        return curr.loaded &&
            level.index > prev.status.level.index &&
            (level == BudgetLevel.warning || level == BudgetLevel.exceeded);
      },
      listener: (context, state) {
        final message = budgetAlertMessage(
          context.l10n,
          state.status,
          context.languageCode,
        );
        if (message == null) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
      },
      child: child,
    );
  }
}
