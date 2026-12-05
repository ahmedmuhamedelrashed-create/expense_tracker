import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/context_ext.dart';
import '../../../../core/widgets/month_switcher.dart';
import '../../../budget/presentation/widgets/budget_banner.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/expense_category.dart';
import '../bloc/expense_list_bloc.dart';
import '../category_ui.dart';

class ExpenseListPage extends StatelessWidget {
  const ExpenseListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final month = context.select((ExpenseListBloc b) => b.state.month);
    return Scaffold(
      appBar: AppBar(
        title: MonthSwitcher(
          month: month,
          onChanged: (m) =>
              context.read<ExpenseListBloc>().add(ExpenseListMonthChanged(m)),
        ),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/expense/new'),
        icon: const Icon(Icons.add),
        label: Text(l10n.addExpense),
      ),
      body: BlocBuilder<ExpenseListBloc, ExpenseListState>(
        builder: (context, state) {
          if (state.status == ExpenseListStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status == ExpenseListStatus.failure) {
            return Center(
              child: FilledButton(
                onPressed: () => context.read<ExpenseListBloc>().add(
                  const ExpenseListStarted(),
                ),
                child: Text(l10n.retry),
              ),
            );
          }
          return Column(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: BudgetBanner(),
              ),
              _FilterChips(selected: state.categoryFilter),
              _TotalRow(totalMinor: state.visibleTotalMinor),
              Expanded(
                child: state.visible.isEmpty
                    ? const _EmptyState()
                    : ListView.separated(
                        padding: const EdgeInsets.only(bottom: 88),
                        itemCount: state.visible.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, i) =>
                            _ExpenseTile(expense: state.visible[i]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FilterChips extends StatelessWidget {
  const _FilterChips({required this.selected});

  final ExpenseCategory? selected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    void select(ExpenseCategory? c) => context.read<ExpenseListBloc>().add(
      ExpenseListCategoryFilterChanged(c),
    );
    return SizedBox(
      height: 56,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        children: [
          ChoiceChip(
            label: Text(l10n.filterAll),
            selected: selected == null,
            onSelected: (_) => select(null),
          ),
          for (final c in ExpenseCategory.values)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 8),
              child: ChoiceChip(
                avatar: Icon(c.icon, size: 18, color: c.color),
                label: Text(c.label(l10n)),
                selected: selected == c,
                onSelected: (_) => select(c),
              ),
            ),
        ],
      ),
    );
  }
}

class _TotalRow extends StatelessWidget {
  const _TotalRow({required this.totalMinor});

  final int totalMinor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(context.l10n.monthTotal),
          Text(
            context.money(totalMinor),
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.receipt_long_outlined, size: 56),
          const SizedBox(height: 12),
          Text(l10n.noExpenses, style: Theme.of(context).textTheme.titleMedium),
          Text(l10n.noExpensesHint),
        ],
      ),
    );
  }
}

class _ExpenseTile extends StatelessWidget {
  const _ExpenseTile({required this.expense});

  final Expense expense;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<ExpenseListBloc>();
    final messenger = ScaffoldMessenger.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Dismissible(
      key: ValueKey(expense.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: scheme.errorContainer,
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Icon(Icons.delete, color: scheme.onErrorContainer),
      ),
      onDismissed: (_) {
        bloc.add(ExpenseDeleted(expense));
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(l10n.expenseDeleted),
              action: SnackBarAction(
                label: l10n.undo,
                onPressed: () => bloc.add(ExpenseDeleteUndone(expense)),
              ),
            ),
          );
      },
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: expense.category.color.withValues(alpha: 0.15),
          child: Icon(expense.category.icon, color: expense.category.color),
        ),
        title: Text(expense.title),
        subtitle: Text(
          '${expense.category.label(l10n)} · '
          '${DateFormat.MMMd(context.languageCode).format(expense.date)}',
        ),
        trailing: Text(
          context.money(expense.amountMinor),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        onTap: () => context.push('/expense/${expense.id}'),
      ),
    );
  }
}
