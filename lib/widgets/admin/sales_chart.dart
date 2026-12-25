import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:kitchen_order_mgmt_app/core/theme/app_theme.dart';
import 'package:kitchen_order_mgmt_app/services/analytics_service.dart';
import 'package:kitchen_order_mgmt_app/widgets/admin/chart_helpers.dart';

/// Sales by hour: orange line with a soft fill underneath.
class SalesChart extends StatelessWidget {
  final DateTime? selectedDate;
  const SalesChart({super.key, this.selectedDate});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Map<int, double>>(
      stream: AnalyticsService().getHourlySales(selectedDate),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final data = snapshot.data!;
        if (data.values.every((v) => v == 0)) {
          return ChartHelpers.empty("No paid orders yet");
        }

        // One point for every hour of the day (hours with no sales = 0)
        final spots = List.generate(
          24,
          (h) => FlSpot(h.toDouble(), data[h] ?? 0),
        );

        final maxValue = spots.map((e) => e.y).reduce((a, b) => a > b ? a : b);
        final interval = ChartHelpers.niceInterval(maxValue);

        return LineChart(
          LineChartData(
            minX: 0,
            maxX: 23,
            minY: 0,
            maxY: interval * 5,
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
                  interval: 3,
                  reservedSize: 28,
                  getTitlesWidget: (value, meta) {
                    if (value % 3 != 0) return const SizedBox();
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: ChartHelpers.axisText(
                        ChartHelpers.hourLabel(value),
                      ),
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
            lineTouchData: LineTouchData(
              touchTooltipData: LineTouchTooltipData(
                getTooltipColor: (_) => AppColors.surface,
                getTooltipItems: (touched) => touched.map((spot) {
                  return LineTooltipItem(
                    "${ChartHelpers.hourLabel(spot.x)} · ${ChartHelpers.money(spot.y)}",
                    AppText.body(size: 13, weight: FontWeight.w700),
                  );
                }).toList(),
              ),
            ),
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                isCurved: true,
                preventCurveOverShooting: true,
                color: AppColors.accent,
                barWidth: 3,
                dotData: FlDotData(show: false),
                belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.accent.withValues(alpha: 0.35),
                      AppColors.accent.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
