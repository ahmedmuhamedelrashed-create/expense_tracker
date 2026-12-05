import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/context_ext.dart';
import '../../../../core/utils/money.dart';
import '../../domain/budget_status.dart';
import '../bloc/budget_bloc.dart';
import '../budget_messages.dart';

class BudgetPage extends StatelessWidget {
  const BudgetPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.budgetTitle)),
      body: BlocBuilder<BudgetBloc, BudgetState>(
        builder: (context, state) {
          if (!state.loaded) {
            return const Center(child: CircularProgressIndicator());
          }
          final status = state.status;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (status.level == BudgetLevel.notSet)
                _NotSet(spentMinor: state.spentMinor)
              else
                _Progress(status: status),
              const SizedBox(height: 16),
              FilledButton.icon(
                icon: const Icon(Icons.edit),
                label: Text(
                  status.level == BudgetLevel.notSet
                      ? l10n.budgetSet
                      : l10n.budgetEdit,
                ),
                onPressed: () => _showEditDialog(context, state.budgetMinor),
              ),
              if (status.level != BudgetLevel.notSet)
                TextButton(
                  onPressed: () =>
                      context.read<BudgetBloc>().add(const BudgetCleared()),
                  child: Text(l10n.budgetClear),
                ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _showEditDialog(BuildContext context, int? current) async {
    final bloc = context.read<BudgetBloc>();
    final l10n = context.l10n;
    final controller = TextEditingController(
      text: current == null ? '' : (current / 100).toStringAsFixed(2),
    );
    final formKey = GlobalKey<FormState>();

    final amount = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.budgetTitle),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: l10n.fieldAmount,
              suffixText: l10n.currencySymbol,
            ),
            validator: (v) => parseAmountToMinor(v ?? '') == null
                ? l10n.validationAmount
                : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(
                  dialogContext,
                  parseAmountToMinor(controller.text),
                );
              }
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    controller.dispose();
    if (amount != null) bloc.add(BudgetAmountSet(amount));
  }
}

class _NotSet extends StatelessWidget {
  const _NotSet({required this.spentMinor});

  final int spentMinor;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.budgetNotSet,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(l10n.budgetNotSetHint),
            const SizedBox(height: 12),
            Text('${l10n.budgetSpent}: ${context.money(spentMinor)}'),
          ],
        ),
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.status});

  final BudgetStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final color = switch (status.level) {
      BudgetLevel.exceeded => scheme.error,
      BudgetLevel.warning => scheme.tertiary,
      _ => scheme.primary,
    };
    final over = status.level == BudgetLevel.exceeded;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.money(status.budgetMinor!),
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: status.ratio.clamp(0, 1).toDouble(),
              minHeight: 10,
              color: color,
              borderRadius: BorderRadius.circular(5),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.budgetUsed(percentLabel(status.ratio, context.languageCode)),
            ),
            const Divider(height: 24),
            Text('${l10n.budgetSpent}: ${context.money(status.spentMinor)}'),
            Text(
              over
                  ? '${l10n.budgetOver} ${context.money(-status.remainingMinor)}'
                  : '${l10n.budgetRemaining}: ${context.money(status.remainingMinor)}',
              style: TextStyle(color: over ? scheme.error : null),
            ),
          ],
        ),
      ),
    );
  }
}
