import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/context_ext.dart';
import '../../../expenses/presentation/category_ui.dart';
import '../../domain/monthly_stats.dart';

/// Donut chart plus a legend. The legend is plain widgets: fl_chart's own
/// labels get cramped with nine categories.
class CategoryPieChart extends StatefulWidget {
  const CategoryPieChart({required this.stats, super.key});

  final MonthlyStats stats;

  @override
  State<CategoryPieChart> createState() => _CategoryPieChartState();
}

class _CategoryPieChartState extends State<CategoryPieChart> {
  int? _touchedIndex;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final entries = widget.stats.byCategory;
    final total = widget.stats.totalMinor;

    return Column(
      children: [
        SizedBox(
          height: 200,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 48,
              pieTouchData: PieTouchData(
                touchCallback: (event, response) => setState(() {
                  _touchedIndex = event.isInterestedForInteractions
                      ? response?.touchedSection?.touchedSectionIndex
                      : null;
                }),
              ),
              sections: [
                for (var i = 0; i < entries.length; i++)
                  PieChartSectionData(
                    value: entries[i].value / 100,
                    color: entries[i].key.color,
                    radius: i == _touchedIndex ? 60 : 50,
                    title: '${(entries[i].value * 100 / total).round()}%',
                    titleStyle: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        for (final entry in entries)
          ListTile(
            dense: true,
            leading: Icon(entry.key.icon, color: entry.key.color),
            title: Text(entry.key.label(l10n)),
            trailing: Text(context.money(entry.value)),
          ),
      ],
    );
  }
}
