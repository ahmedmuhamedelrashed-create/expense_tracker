import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/clock.dart';
import '../../../../core/utils/month.dart';
import '../../../expenses/domain/entities/expense.dart';
import '../../../expenses/domain/expense_repository.dart';
import '../../domain/monthly_stats.dart';

sealed class StatsEvent {
  const StatsEvent();
}

class StatsStarted extends StatsEvent {
  const StatsStarted();
}

class StatsMonthChanged extends StatsEvent {
  const StatsMonthChanged(this.month);
  final DateTime month;
}

class StatsState extends Equatable {
  const StatsState({required this.month, this.all = const [], this.stats});

  final DateTime month;
  final List<Expense> all;

  /// Null until the first emission from the repository.
  final MonthlyStats? stats;

  @override
  List<Object?> get props => [month, all, stats];
}

class StatsBloc extends Bloc<StatsEvent, StatsState> {
  StatsBloc(this._repository, Now now)
    : super(StatsState(month: monthOf(now()))) {
    on<StatsStarted>(
      (event, emit) => emit.forEach<List<Expense>>(
        _repository.watchAll(),
        onData: (list) => _build(list, state.month),
      ),
    );
    on<StatsMonthChanged>(
      (event, emit) => emit(_build(state.all, monthOf(event.month))),
    );
  }

  final ExpenseRepository _repository;

  StatsState _build(List<Expense> all, DateTime month) => StatsState(
    month: month,
    all: all,
    stats: computeMonthlyStats(all, month),
  );
}
