import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/monthly_stats.dart';

/// Cumulative spending through the month. A running total shows the pace
/// against the budget better than isolated daily bars.
class DailyLineChart extends StatelessWidget {
  const DailyLineChart({required this.stats, super.key});

  final MonthlyStats stats;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    var running = 0;
    final spots = <FlSpot>[
      for (var i = 0; i < stats.dailyMinor.length; i++)
        FlSpot((i + 1).toDouble(), (running += stats.dailyMinor[i]) / 100),
    ];

    // Charts draw left-to-right even in Arabic: time axes read the same way
    // in both languages here, and fl_chart does not mirror itself.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: SizedBox(
        height: 180,
        child: LineChart(
          LineChartData(
            minX: 1,
            maxX: stats.dailyMinor.length.toDouble(),
            minY: 0,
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
                  interval: 5,
                  getTitlesWidget: (value, meta) => SideTitleWidget(
                    meta: meta,
                    child: Text(value.toInt().toString()),
                  ),
                ),
              ),
            ),
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                isCurved: false,
                color: color,
                barWidth: 3,
                dotData: const FlDotData(show: false),
                belowBarData: BarAreaData(
                  show: true,
                  color: color.withValues(alpha: 0.15),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
