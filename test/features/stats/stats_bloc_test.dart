import 'package:expense_tracker/features/stats/presentation/bloc/stats_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';

void main() {
  test('recomputes on month change and on repository writes', () async {
    final repo = FakeExpenseRepository([makeExpense(amountMinor: 700)]);
    final bloc = StatsBloc(repo, () => DateTime(2026, 12, 3))
      ..add(const StatsStarted());

    await bloc.stream.firstWhere((s) => s.stats != null);
    expect(bloc.state.stats!.totalMinor, 700);

    // Subscribe before triggering: bloc.stream is broadcast, so an emission
    // that happens before firstWhere listens is lost.
    final updated = bloc.stream.firstWhere((s) => s.stats!.totalMinor == 1000);
    await repo.add(makeExpense(id: 'b', amountMinor: 300));
    await updated;

    bloc.add(StatsMonthChanged(DateTime(2026, 11)));
    await bloc.stream.firstWhere((s) => s.month == DateTime(2026, 11));
    expect(bloc.state.stats!.totalMinor, 0);
    expect(bloc.state.stats!.previousMonthMinor, 0);
    await bloc.close();
  });
}
