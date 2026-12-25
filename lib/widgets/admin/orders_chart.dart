import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:kitchen_order_mgmt_app/core/theme/app_theme.dart';
import 'package:kitchen_order_mgmt_app/services/analytics_service.dart';
import 'package:kitchen_order_mgmt_app/widgets/admin/chart_helpers.dart';

/// Orders by hour: amber bars, one per hour of the day.
class OrdersChart extends StatelessWidget {
  final DateTime? selectedDate;
  const OrdersChart({super.key, this.selectedDate});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Map<int, int>>(
      stream: AnalyticsService().getHourlyOrders(selectedDate),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final data = snapshot.data!;
        if (data.values.every((v) => v == 0)) {
          return ChartHelpers.empty("No orders yet");
        }

        final maxValue = data.values
            .reduce((a, b) => a > b ? a : b)
            .toDouble();
        final interval = ChartHelpers.niceInterval(maxValue < 5 ? 5 : maxValue);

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
                  reservedSize: 40,
                  getTitlesWidget: (value, meta) => Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChartHelpers.axisText(value.toInt().toString()),
                  ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 28,
                  getTitlesWidget: (value, meta) {
                    if (value.toInt() % 3 != 0) return const SizedBox();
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
            barTouchData: BarTouchData(
              touchTooltipData: BarTouchTooltipData(
                getTooltipColor: (_) => AppColors.surface,
                getTooltipItem: (group, groupIndex, rod, rodIndex) {
                  return BarTooltipItem(
                    "${ChartHelpers.hourLabel(group.x)} · ${rod.toY.toInt()} orders",
                    AppText.body(size: 13, weight: FontWeight.w700),
                  );
                },
              ),
            ),
            barGroups: List.generate(24, (h) {
              return BarChartGroupData(
                x: h,
                barRods: [
                  BarChartRodData(
                    toY: (data[h] ?? 0).toDouble(),
                    color: AppColors.amber,
                    width: 8,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(4),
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
