import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/clock.dart';
import '../../../../core/utils/month.dart';
import '../../../expenses/domain/entities/expense.dart';
import '../../../expenses/domain/expense_repository.dart';
import '../../domain/budget_repository.dart';
import '../../domain/budget_status.dart';

sealed class BudgetEvent {
  const BudgetEvent();
}

class BudgetStarted extends BudgetEvent {
  const BudgetStarted();
}

class BudgetAmountSet extends BudgetEvent {
  const BudgetAmountSet(this.amountMinor);
  final int amountMinor;
}

class BudgetCleared extends BudgetEvent {
  const BudgetCleared();
}

class BudgetState extends Equatable {
  const BudgetState({
    this.budgetMinor,
    this.spentMinor = 0,
    this.loaded = false,
  });

  final int? budgetMinor;

  /// Spending in the current calendar month.
  final int spentMinor;

  /// False until both the budget and the expenses were read once; keeps the
  /// UI from flashing "no budget set" on startup.
  final bool loaded;

  BudgetStatus get status =>
      evaluateBudget(budgetMinor: budgetMinor, spentMinor: spentMinor);

  BudgetState copyWith({
    int? budgetMinor,
    bool clearBudget = false,
    int? spentMinor,
    bool? loaded,
  }) {
    return BudgetState(
      budgetMinor: clearBudget ? null : budgetMinor ?? this.budgetMinor,
      spentMinor: spentMinor ?? this.spentMinor,
      loaded: loaded ?? this.loaded,
    );
  }

  @override
  List<Object?> get props => [budgetMinor, spentMinor, loaded];
}

/// Combines two repository streams (budget amount + expenses) into one
/// state. The current month is read on every expense emission, so a month
/// rollover is picked up at the next write or app start.
class BudgetBloc extends Bloc<BudgetEvent, BudgetState> {
  BudgetBloc(this._budgets, this._expenses, this._now)
    : super(const BudgetState()) {
    on<BudgetStarted>(_onStarted);
    on<BudgetAmountSet>((e, _) => _budgets.setMonthlyBudget(e.amountMinor));
    on<BudgetCleared>((e, _) => _budgets.clearMonthlyBudget());
  }

  final BudgetRepository _budgets;
  final ExpenseRepository _expenses;
  final Now _now;

  Future<void> _onStarted(BudgetStarted event, Emitter<BudgetState> emit) {
    // Two forEach calls in parallel inside one handler: both may emit.
    return Future.wait([
      emit.forEach<int?>(
        _budgets.watchMonthlyBudget(),
        onData: (budget) => budget == null
            ? state.copyWith(clearBudget: true)
            : state.copyWith(budgetMinor: budget),
      ),
      emit.forEach<List<Expense>>(
        _expenses.watchAll(),
        onData: (list) {
          final current = monthOf(_now());
          final spent = list
              .where((e) => isSameMonth(e.date, current))
              .fold<int>(0, (sum, e) => sum + e.amountMinor);
          return state.copyWith(spentMinor: spent, loaded: true);
        },
      ),
    ]);
  }
}
