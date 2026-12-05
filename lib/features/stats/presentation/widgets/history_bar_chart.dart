import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/context_ext.dart';
import '../../domain/monthly_stats.dart';

/// Totals for the last months; the selected month is highlighted.
class HistoryBarChart extends StatelessWidget {
  const HistoryBarChart({required this.stats, super.key});

  final MonthlyStats stats;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final locale = context.languageCode;
    final history = stats.history;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: SizedBox(
        height: 180,
        child: BarChart(
          BarChartData(
            gridData: const FlGridData(drawVerticalLine: false),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(),
              rightTitles: const AxisTitles(),
              leftTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: true, reservedSize: 44),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) => SideTitleWidget(
                    meta: meta,
                    child: Text(
                      DateFormat.MMM(locale)
                          .format(history[value.toInt()].month),
                    ),
                  ),
                ),
              ),
            ),
            barGroups: [
              for (var i = 0; i < history.length; i++)
                BarChartGroupData(
                  x: i,
                  barRods: [
                    BarChartRodData(
                      toY: history[i].totalMinor / 100,
                      width: 18,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(4),
                      ),
                      color: i == history.length - 1
                          ? scheme.primary
                          : scheme.primary.withValues(alpha: 0.4),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
