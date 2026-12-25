import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:kitchen_order_mgmt_app/core/theme/app_theme.dart';
import 'package:kitchen_order_mgmt_app/services/analytics_service.dart';
import 'package:kitchen_order_mgmt_app/widgets/admin/chart_helpers.dart';

/// Daily sales for the last 7 days: one bar per day, today highlighted.
class DailySalesChart extends StatelessWidget {
  const DailySalesChart({super.key});

  static const _dayNames = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Map<int, double>>(
      stream: AnalyticsService().getDailySalesTrend(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        // The service fills the map oldest day first, so this order is
        // "6 days ago ... today" (keys are weekdays: 1 = Mon ... 7 = Sun).
        final entries = snapshot.data!.entries.toList();
        if (entries.isEmpty) return ChartHelpers.empty("No sales yet");

        final todayIndex = entries.length - 1;
        double maxValue = entries
            .map((e) => e.value)
            .reduce((a, b) => a > b ? a : b);
        if (maxValue == 0) maxValue = 100;
        final interval = ChartHelpers.niceInterval(maxValue);

        return BarChart(
          BarChartData(
            minY: 0,
            maxY: interval * 5,
            alignment: BarChartAlignment.spaceAround,
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: interval,
              getDrawingHorizontalLine: (value) =>
                  FlLine(color: ChartHelpers.grid, strokeWidth: 1),
            ),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  interval: interval,
                  reservedSize: 52,
                  getTitlesWidget: (value, meta) => Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChartHelpers.axisText(ChartHelpers.money(value)),
                  ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 28,
                  getTitlesWidget: (value, meta) {
                    final i = value.toInt();
                    if (i < 0 || i >= entries.length) return const SizedBox();
                    final label = i == todayIndex
                        ? "Today"
                        : _dayNames[entries[i].key - 1];
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: ChartHelpers.axisText(label),
                    );
                  },
                ),
              ),
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
            ),
            barTouchData: BarTouchData(
              touchTooltipData: BarTouchTooltipData(
                getTooltipColor: (_) => AppColors.surface,
                getTooltipItem: (group, groupIndex, rod, rodIndex) {
                  return BarTooltipItem(
                    ChartHelpers.money(rod.toY),
                    AppText.body(size: 13, weight: FontWeight.w700),
                  );
                },
              ),
            ),
            barGroups: List.generate(entries.length, (i) {
              return BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: entries[i].value,
                    color: i == todayIndex
                        ? AppColors.accent
                        : ChartHelpers.dimBar,
                    width: 26,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(6),
                    ),
                  ),
                ],
              );
            }),
          ),
        );
      },
    );
  }
}
