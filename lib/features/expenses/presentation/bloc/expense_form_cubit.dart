import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/expense.dart';
import '../../domain/entities/expense_category.dart';
import '../../domain/expense_repository.dart';

enum ExpenseFormStatus { loading, editing, saving, saved, notFound, failure }

class ExpenseFormState extends Equatable {
  const ExpenseFormState({required this.status, this.initial});

  final ExpenseFormStatus status;

  /// The expense being edited; null when adding.
  final Expense? initial;

  @override
  List<Object?> get props => [status, initial];
}

class ExpenseFormCubit extends Cubit<ExpenseFormState> {
  ExpenseFormCubit(this._repository, this._uuid)
    : super(const ExpenseFormState(status: ExpenseFormStatus.editing));

  final ExpenseRepository _repository;
  final Uuid _uuid;

  Future<void> load(String id) async {
    emit(const ExpenseFormState(status: ExpenseFormStatus.loading));
    final expense = await _repository.getById(id);
    emit(
      expense == null
          ? const ExpenseFormState(status: ExpenseFormStatus.notFound)
          : ExpenseFormState(
              status: ExpenseFormStatus.editing,
              initial: expense,
            ),
    );
  }

  /// Adds when there is no [ExpenseFormState.initial], updates otherwise.
  Future<void> submit({
    required String title,
    required int amountMinor,
    required ExpenseCategory category,
    required DateTime date,
    required String note,
  }) async {
    final initial = state.initial;
    emit(ExpenseFormState(status: ExpenseFormStatus.saving, initial: initial));
    try {
      if (initial == null) {
        await _repository.add(
          Expense(
            id: _uuid.v4(),
            title: title,
            amountMinor: amountMinor,
            category: category,
            date: date,
            note: note,
          ),
        );
      } else {
        await _repository.update(
          initial.copyWith(
            title: title,
            amountMinor: amountMinor,
            category: category,
            date: date,
            note: note,
          ),
        );
      }
      emit(ExpenseFormState(status: ExpenseFormStatus.saved, initial: initial));
    } catch (_) {
      emit(
        ExpenseFormState(status: ExpenseFormStatus.failure, initial: initial),
      );
    }
  }
}
