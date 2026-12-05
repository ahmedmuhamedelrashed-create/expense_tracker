import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/context_ext.dart';
import '../../../../core/widgets/month_switcher.dart';
import '../../domain/monthly_stats.dart';
import '../bloc/stats_bloc.dart';
import '../widgets/category_pie_chart.dart';
import '../widgets/daily_line_chart.dart';
import '../widgets/history_bar_chart.dart';

class StatsPage extends StatelessWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<StatsBloc, StatsState>(
      builder: (context, state) {
        final stats = state.stats;
        return Scaffold(
          appBar: AppBar(
            centerTitle: true,
            title: MonthSwitcher(
              month: state.month,
              onChanged: (m) =>
                  context.read<StatsBloc>().add(StatsMonthChanged(m)),
            ),
          ),
          body: stats == null
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _TotalCard(stats: stats),
                    const SizedBox(height: 24),
                    _Section(
                      title: l10n.statsByCategory,
                      child: stats.isEmpty
                          ? Text(l10n.statsNoData)
                          : CategoryPieChart(stats: stats),
                    ),
                    if (!stats.isEmpty)
                      _Section(
                        title: l10n.statsDaily,
                        child: DailyLineChart(stats: stats),
                      ),
                    _Section(
                      title: l10n.statsHistory,
                      child: HistoryBarChart(stats: stats),
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({required this.stats});

  final MonthlyStats stats;

  @override
  Widget build(BuildContext context) {
    final change = stats.changeVsPrevious;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.l10n.monthTotal),
            Text(
              context.money(stats.totalMinor),
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            if (change != null)
              Text(
                context.l10n.statsVsPrevious(
                  NumberFormat.decimalPercentPattern(
                    locale: context.languageCode,
                    decimalDigits: 0,
                  ).format(change),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
