import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:kitchen_order_mgmt_app/core/theme/app_theme.dart';
import 'package:kitchen_order_mgmt_app/enums/menu_category.dart';
import 'package:kitchen_order_mgmt_app/services/analytics_service.dart';
import 'package:kitchen_order_mgmt_app/widgets/admin/chart_helpers.dart';

/// Category split: donut chart with the item count in the middle
/// and a legend showing each category's share.
class CategoryPieChart extends StatelessWidget {
  final DateTime? selectedDate;

  const CategoryPieChart({super.key, this.selectedDate});

  static const Map<MenuCategory, Color> categoryColors = {
    MenuCategory.biryani: AppColors.accent,
    MenuCategory.curries: AppColors.amber,
    MenuCategory.starters: Color(0xFF4FB3A9),
    MenuCategory.breads: AppColors.amberSoft,
    MenuCategory.beverages: Color(0xFF8FA3E8),
    MenuCategory.deserts: Color(0xFFD98BA0),
  };

  static const Map<MenuCategory, String> categoryNames = {
    MenuCategory.starters: "Starters",
    MenuCategory.curries: "Curries",
    MenuCategory.breads: "Breads",
    MenuCategory.biryani: "Biryani",
    MenuCategory.beverages: "Beverages",
    MenuCategory.deserts: "Desserts",
  };

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Map<MenuCategory, int>>(
      stream: AnalyticsService().getFoodCategoryDistribution(selectedDate),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        // Biggest category first
        final entries =
            snapshot.data!.entries.where((e) => e.value > 0).toList()
              ..sort((a, b) => b.value.compareTo(a.value));

        final total = entries.fold<int>(0, (sum, e) => sum + e.value);
        if (total == 0) return ChartHelpers.empty("No items ordered yet");

        final donut = SizedBox(
          width: 170,
          height: 170,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  centerSpaceRadius: 58,
                  sectionsSpace: 3,
                  startDegreeOffset: -90,
                  sections: entries.map((e) {
                    return PieChartSectionData(
                      value: e.value.toDouble(),
                      color: categoryColors[e.key],
                      radius: 24,
                      showTitle: false,
                    );
                  }).toList(),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text("$total", style: AppText.display(size: 28)),
                  Text(
                    "items",
                    style: AppText.body(size: 12, color: AppColors.muted),
                  ),
                ],
              ),
            ],
          ),
        );

        final legend = Column(
          mainAxisSize: MainAxisSize.min,
          children: entries.map((e) {
            final percent = (e.value / total * 100).round();
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: categoryColors[e.key],
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      categoryNames[e.key] ?? e.key.name,
                      style: AppText.body(size: 14, color: AppColors.textSoft),
                    ),
                  ),
                  Text(
                    "$percent%",
                    style: AppText.mono(size: 14, color: AppColors.text),
                  ),
                ],
              ),
            );
          }).toList(),
        );

        return LayoutBuilder(
          builder: (context, constraints) {
            // Narrow card: donut on top, legend below
            if (constraints.maxWidth < 380) {
              return SingleChildScrollView(
                child: Column(
                  children: [donut, const SizedBox(height: 16), legend],
                ),
              );
            }
            return Row(
              children: [
                donut,
                const SizedBox(width: 28),
                Expanded(child: legend),
              ],
            );
          },
        );
      },
    );
  }
}
