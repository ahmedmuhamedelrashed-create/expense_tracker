import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/context_ext.dart';
import '../../../../core/utils/money.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/expense_category.dart';
import '../bloc/expense_form_cubit.dart';
import '../category_ui.dart';

/// Used for both add (`/expense/new`) and edit (`/expense/:id`); the cubit
/// decides based on whether it loaded an existing expense.
class ExpenseFormPage extends StatelessWidget {
  const ExpenseFormPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<ExpenseFormCubit, ExpenseFormState>(
      listenWhen: (prev, curr) => curr.status != prev.status,
      listener: (context, state) {
        if (state.status == ExpenseFormStatus.saved) context.pop();
        if (state.status == ExpenseFormStatus.failure) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(l10n.errorGeneric)));
        }
      },
      builder: (context, state) {
        final body = switch (state.status) {
          ExpenseFormStatus.loading => const Center(
            child: CircularProgressIndicator(),
          ),
          ExpenseFormStatus.notFound => Center(
            child: Text(l10n.expenseNotFound),
          ),
          _ => _ExpenseForm(
            initial: state.initial,
            saving: state.status == ExpenseFormStatus.saving,
          ),
        };
        return Scaffold(
          appBar: AppBar(
            title: Text(
              state.initial == null ? l10n.addExpense : l10n.editExpense,
            ),
          ),
          body: body,
        );
      },
    );
  }
}

class _ExpenseForm extends StatefulWidget {
  const _ExpenseForm({required this.initial, required this.saving});

  final Expense? initial;
  final bool saving;

  @override
  State<_ExpenseForm> createState() => _ExpenseFormState();
}

class _ExpenseFormState extends State<_ExpenseForm> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.initial?.title);
  late final _amount = TextEditingController(
    text: widget.initial == null
        ? ''
        : (widget.initial!.amountMinor / 100).toStringAsFixed(2),
  );
  late final _note = TextEditingController(text: widget.initial?.note);
  late ExpenseCategory _category =
      widget.initial?.category ?? ExpenseCategory.food;
  late DateTime _date = widget.initial?.date ?? DateTime.now();

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 366)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<ExpenseFormCubit>().submit(
      title: _title.text.trim(),
      amountMinor: parseAmountToMinor(_amount.text)!,
      category: _category,
      date: _date,
      note: _note.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            controller: _title,
            decoration: InputDecoration(labelText: l10n.fieldTitle),
            textInputAction: TextInputAction.next,
            validator: (v) => (v == null || v.trim().isEmpty)
                ? l10n.validationRequired
                : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _amount,
            decoration: InputDecoration(
              labelText: l10n.fieldAmount,
              suffixText: l10n.currencySymbol,
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: (v) => parseAmountToMinor(v ?? '') == null
                ? l10n.validationAmount
                : null,
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<ExpenseCategory>(
            initialValue: _category,
            decoration: InputDecoration(labelText: l10n.fieldCategory),
            items: [
              for (final c in ExpenseCategory.values)
                DropdownMenuItem(
                  value: c,
                  child: Row(
                    children: [
                      Icon(c.icon, color: c.color, size: 20),
                      const SizedBox(width: 12),
                      Text(c.label(l10n)),
                    ],
                  ),
                ),
            ],
            onChanged: (c) => setState(() => _category = c!),
          ),
          const SizedBox(height: 16),
          InkWell(
            onTap: _pickDate,
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: l10n.fieldDate,
                suffixIcon: const Icon(Icons.calendar_today),
              ),
              child: Text(DateFormat.yMMMd(context.languageCode).format(_date)),
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _note,
            decoration: InputDecoration(labelText: l10n.fieldNote),
            maxLines: 2,
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: widget.saving ? null : _submit,
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }
}
