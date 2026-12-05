import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/clock.dart';
import '../../../../core/utils/month.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/expense_category.dart';
import '../../domain/expense_repository.dart';

// ---- events
sealed class ExpenseListEvent {
  const ExpenseListEvent();
}

class ExpenseListStarted extends ExpenseListEvent {
  const ExpenseListStarted();
}

class ExpenseListMonthChanged extends ExpenseListEvent {
  const ExpenseListMonthChanged(this.month);
  final DateTime month;
}

/// null clears the filter.
class ExpenseListCategoryFilterChanged extends ExpenseListEvent {
  const ExpenseListCategoryFilterChanged(this.category);
  final ExpenseCategory? category;
}

class ExpenseDeleted extends ExpenseListEvent {
  const ExpenseDeleted(this.expense);
  final Expense expense;
}

/// Re-inserts the expense removed by [ExpenseDeleted] (snackbar undo).
class ExpenseDeleteUndone extends ExpenseListEvent {
  const ExpenseDeleteUndone(this.expense);
  final Expense expense;
}

// ---- state
enum ExpenseListStatus { loading, loaded, failure }

class ExpenseListState extends Equatable {
  const ExpenseListState({
    required this.month,
    this.status = ExpenseListStatus.loading,
    this.all = const [],
    this.categoryFilter,
  });

  final DateTime month;
  final ExpenseListStatus status;

  /// Every stored expense. Month and filter are applied in getters so the
  /// repository stream never has to be re-subscribed when they change.
  final List<Expense> all;
  final ExpenseCategory? categoryFilter;

  List<Expense> get inMonth =>
      all.where((e) => isSameMonth(e.date, month)).toList();

  List<Expense> get visible => categoryFilter == null
      ? inMonth
      : inMonth.where((e) => e.category == categoryFilter).toList();

  int get visibleTotalMinor => visible.fold(0, (sum, e) => sum + e.amountMinor);

  ExpenseListState copyWith({
    DateTime? month,
    ExpenseListStatus? status,
    List<Expense>? all,
    ExpenseCategory? categoryFilter,
    bool clearFilter = false,
  }) {
    return ExpenseListState(
      month: month ?? this.month,
      status: status ?? this.status,
      all: all ?? this.all,
      categoryFilter: clearFilter
          ? null
          : categoryFilter ?? this.categoryFilter,
    );
  }

  @override
  List<Object?> get props => [month, status, all, categoryFilter];
}

// ---- bloc
class ExpenseListBloc extends Bloc<ExpenseListEvent, ExpenseListState> {
  ExpenseListBloc(this._repository, Now now)
    : super(ExpenseListState(month: monthOf(now()))) {
    on<ExpenseListStarted>(_onStarted);
    on<ExpenseListMonthChanged>(
      (event, emit) => emit(state.copyWith(month: monthOf(event.month))),
    );
    on<ExpenseListCategoryFilterChanged>(
      (event, emit) => emit(
        event.category == null
            ? state.copyWith(clearFilter: true)
            : state.copyWith(categoryFilter: event.category),
      ),
    );
    on<ExpenseDeleted>((event, _) => _repository.delete(event.expense.id));
    on<ExpenseDeleteUndone>((event, _) => _repository.add(event.expense));
  }

  final ExpenseRepository _repository;

  /// emit.forEach keeps this handler alive for the life of the stream, which
  /// is why the other handlers are separate events processed concurrently.
  Future<void> _onStarted(
    ExpenseListStarted event,
    Emitter<ExpenseListState> emit,
  ) {
    return emit.forEach<List<Expense>>(
      _repository.watchAll(),
      onData: (list) =>
          state.copyWith(all: list, status: ExpenseListStatus.loaded),
      onError: (_, _) => state.copyWith(status: ExpenseListStatus.failure),
    );
  }
}
