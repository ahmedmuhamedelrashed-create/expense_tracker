# Chart layer (fl_chart)

All numbers come from `MonthlyStats` (lib/features/stats/domain/monthly_stats.dart), computed by `computeMonthlyStats` in one pass over the expenses: month total, per-category totals sorted descending, per-day buckets (length = days in month), last 6 months, previous month total. Widgets only map this to chart data; no aggregation in widgets.

- `CategoryPieChart`: `PieChart` donut, touch grows a section (`PieTouchData` + local `setState`, the only state a chart widget owns). Legend is plain `ListTile`s.
- `DailyLineChart`: cumulative spend per day, `LineChart` with `belowBarData` fill.
- `HistoryBarChart`: `BarChart` for 6 months, selected month in full colour.

Charts take values in major units (`minor / 100`) as doubles because fl_chart plots doubles; money display still goes through `formatMoney`. Axis labels use `SideTitleWidget(meta: ...)`.

RTL: fl_chart does not mirror itself. The line and bar charts are wrapped in `Directionality(textDirection: ltr)` so time reads left to right in both languages; legends and text stay RTL. Remove the wrapper if you prefer mirrored charts, and check the axis titles.

`StatsBloc` holds the raw list and the selected month and rebuilds `MonthlyStats` on either change (lib/features/stats/presentation/bloc/stats_bloc.dart).
