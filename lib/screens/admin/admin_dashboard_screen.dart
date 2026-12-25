import 'package:flutter/material.dart';
import 'package:kitchen_order_mgmt_app/core/theme/app_theme.dart';
import 'package:kitchen_order_mgmt_app/services/analytics_service.dart';
import 'package:kitchen_order_mgmt_app/services/kitchen_service.dart';
import 'package:kitchen_order_mgmt_app/widgets/admin/category_pie_chart.dart';
import 'package:kitchen_order_mgmt_app/widgets/admin/chart_helpers.dart';
import 'package:kitchen_order_mgmt_app/widgets/admin/daily_sales_chart.dart';
import 'package:kitchen_order_mgmt_app/widgets/admin/metric_card.dart';
import 'package:kitchen_order_mgmt_app/widgets/admin/orders_chart.dart';
import 'package:kitchen_order_mgmt_app/widgets/admin/sales_chart.dart';

/// Admin dashboard ("Restaurant analytics") in the Midnight Kitchen look.
/// All numbers come from AnalyticsService; this file only lays them out.
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  // null = All time. Opens on today.
  DateTime? selectedDate = _today();

  static DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  static const _months = [
    "January", "February", "March", "April", "May", "June",
    "July", "August", "September", "October", "November", "December",
  ];
  static const _weekdays = [
    "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday",
    "Sunday",
  ];

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool get _isToday =>
      selectedDate != null && _isSameDay(selectedDate!, DateTime.now());

  bool get _isPickedDate => selectedDate != null && !_isToday;

  /// "today", "on 20/12" or "" (all time) — used in tile titles.
  String get _when {
    if (selectedDate == null) return "";
    if (_isToday) return "today";
    return "on ${selectedDate!.day}/${selectedDate!.month}";
  }

  /// Big heading above the tiles.
  String get _heading {
    if (selectedDate == null) return "All time";
    final d = selectedDate!;
    return "${_weekdays[d.weekday - 1]}, ${d.day} ${_months[d.month - 1]}";
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(2026),
      lastDate: DateTime.now(),
    );

    if (date != null) {
      setState(() => selectedDate = date);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.kitchenBg,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final isMobile = width < 700;
            final isTablet = width >= 700 && width < 1100;

            return Column(
              children: [
                _header(isMobile),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: isMobile ? 16 : 32,
                      vertical: 24,
                    ),
                    child: _body(isMobile, isTablet),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // ---------------- HEADER ----------------

  Widget _header(bool isMobile) {
    final title = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.accent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.insights_rounded,
            color: AppColors.kitchenBg,
            size: 22,
          ),
        ),
        const SizedBox(width: 14),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Restaurant analytics", style: AppText.display(size: 22)),
            Text(
              "ROYAL SPICE · ADMIN",
              style: AppText.body(
                size: 12,
                color: AppColors.muted,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ],
    );

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 32,
        vertical: 16,
      ),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFF2E241F))),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 16,
        runSpacing: 14,
        children: [title, _dateFilter()],
      ),
    );
  }

  /// Today · Pick a date · All time
  Widget _dateFilter() {
    String pickLabel = "Pick a date";
    if (_isPickedDate) {
      pickLabel =
          "${selectedDate!.day} ${_months[selectedDate!.month - 1].substring(0, 3)}";
    }

    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _filterButton(
            label: "Today",
            active: _isToday,
            onTap: () => setState(() => selectedDate = _today()),
          ),
          _filterButton(
            label: pickLabel,
            icon: Icons.calendar_month_outlined,
            active: _isPickedDate,
            onTap: _pickDate,
          ),
          _filterButton(
            label: "All time",
            active: selectedDate == null,
            onTap: () => setState(() => selectedDate = null),
          ),
        ],
      ),
    );
  }

  Widget _filterButton({
    required String label,
    required bool active,
    required VoidCallback onTap,
    IconData? icon,
  }) {
    final color = active ? AppColors.kitchenBg : AppColors.textSoft;

    return Material(
      color: active ? AppColors.accent : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: color),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: AppText.body(
                  size: 14,
                  weight: active ? FontWeight.w700 : FontWeight.w500,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------- BODY ----------------

  Widget _body(bool isMobile, bool isTablet) {
    const gap = SizedBox(height: 22);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.end,
          spacing: 16,
          runSpacing: 4,
          children: [
            Text(_heading, style: AppText.display(size: isMobile ? 24 : 30)),
            Text(
              "Updates live from Firestore",
              style: AppText.body(size: 14, color: AppColors.muted),
            ),
          ],
        ),
        gap,
        _metrics(isMobile ? 2 : (isTablet ? 3 : 6)),
        gap,
        _pair(
          isMobile,
          _panel(
            title: "Sales by hour",
            subtitle: "Paid orders",
            height: 250,
            child: SalesChart(selectedDate: selectedDate),
          ),
          _panel(
            title: "Orders by hour",
            height: 250,
            child: OrdersChart(selectedDate: selectedDate),
          ),
        ),
        gap,
        _pair(
          isMobile,
          _panel(
            title: "Daily sales",
            subtitle: "Last 7 days",
            height: 240,
            child: const DailySalesChart(),
          ),
          _panel(
            title: "Category split",
            subtitle: "Share of items",
            height: isMobile ? 380 : 240,
            child: CategoryPieChart(selectedDate: selectedDate),
          ),
          leftFlex: 3,
          rightFlex: 2,
        ),
        gap,
        _pair(
          isMobile,
          _panel(
            title: "Top selling items",
            child: _rankedList(
              stream: AnalyticsService().getTopSellingItems(selectedDate),
              color: AppColors.veg,
              unit: "sold",
              emptyText: "No items sold yet",
            ),
          ),
          _panel(
            title: "Most redo items",
            subtitle: "Dishes sent back",
            child: _rankedList(
              stream: AnalyticsService().getMostRedoItems(selectedDate),
              color: AppColors.nonVeg,
              unit: "redo",
              emptyText: "No redo orders",
            ),
          ),
        ),
      ],
    );
  }

  /// Two cards side by side (stacked on a phone).
  Widget _pair(
    bool isMobile,
    Widget left,
    Widget right, {
    int leftFlex = 1,
    int rightFlex = 1,
  }) {
    if (isMobile) {
      return Column(children: [left, const SizedBox(height: 16), right]);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: leftFlex, child: left),
        const SizedBox(width: 20),
        Expanded(flex: rightFlex, child: right),
      ],
    );
  }

  /// Dark card with a title and an optional grey note on the right.
  Widget _panel({
    required String title,
    required Widget child,
    String? subtitle,
    double? height,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(child: Text(title, style: AppText.display(size: 20))),
              if (subtitle != null)
                Text(
                  subtitle,
                  style: AppText.body(size: 13, color: AppColors.muted),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (height != null) SizedBox(height: height, child: child) else child,
        ],
      ),
    );
  }

  // ---------------- NUMBER TILES ----------------

  Widget _metrics(int columns) {
    final when = _when;

    final tiles = <Widget>[
      StreamBuilder<double>(
        stream: AnalyticsService().getSales(selectedDate),
        builder: (context, snapshot) => MetricCard(
          title: when.isEmpty ? "Total sales" : "Sales $when",
          value: "₹${(snapshot.data ?? 0).toStringAsFixed(0)}",
          icon: Icons.payments_outlined,
          color: AppColors.veg,
        ),
      ),
      StreamBuilder<int>(
        stream: AnalyticsService().getOrders(selectedDate),
        builder: (context, snapshot) => MetricCard(
          title: when.isEmpty ? "Total orders" : "Orders $when",
          value: "${snapshot.data ?? 0}",
          icon: Icons.receipt_long_outlined,
          color: const Color(0xFF8FA3E8),
        ),
      ),
      StreamBuilder<int>(
        stream: AnalyticsService().getActiveTables(),
        builder: (context, snapshot) => MetricCard(
          title: "Active tables now",
          value: "${snapshot.data ?? 0}",
          icon: Icons.table_restaurant_outlined,
          color: const Color(0xFF4FB3A9),
        ),
      ),
      StreamBuilder<int>(
        stream: KitchenService().getRedoOrdersCount(selectedDate),
        builder: (context, snapshot) => MetricCard(
          title: when.isEmpty ? "Redo orders" : "Redo orders $when",
          value: "${snapshot.data ?? 0}",
          icon: Icons.refresh_rounded,
          color: AppColors.nonVeg,
        ),
      ),
      StreamBuilder<Map<String, dynamic>>(
        stream: AnalyticsService().getPeakOrderHour(selectedDate),
        builder: (context, snapshot) {
          final data = snapshot.data;
          final hasOrders = data != null && (data["orders"] ?? 0) > 0;
          return MetricCard(
            title: "Peak hour",
            value: hasOrders ? ChartHelpers.hourLabel(data["hour"] as num) : "--",
            icon: Icons.schedule_rounded,
            color: AppColors.amber,
          );
        },
      ),
      StreamBuilder<double>(
        stream: AnalyticsService().getAverageOrderValue(selectedDate),
        builder: (context, snapshot) => MetricCard(
          title: "Avg order value",
          value: "₹${(snapshot.data ?? 0).toStringAsFixed(0)}",
          icon: Icons.trending_up_rounded,
          color: AppColors.accent,
        ),
      ),
    ];

    return GridView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        mainAxisExtent: 140,
      ),
      children: tiles,
    );
  }

  // ---------------- RANKED LISTS ----------------

  /// Numbered list with a thin bar showing each item's share.
  Widget _rankedList({
    required Stream<List<Map<String, dynamic>>> stream,
    required Color color,
    required String unit,
    required String emptyText,
  }) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: stream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.all(20),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final items = snapshot.data!;
        if (items.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: ChartHelpers.empty(emptyText),
          );
        }

        final maxQty = items
            .map((e) => (e["qty"] as num).toInt())
            .reduce((a, b) => a > b ? a : b);

        return Column(
          children: List.generate(items.length, (i) {
            final name = items[i]["name"].toString();
            final qty = (items[i]["qty"] as num).toInt();
            final share = maxQty == 0 ? 0.0 : qty / maxQty;

            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: 26,
                        child: Text(
                          "${i + 1}",
                          style: AppText.mono(size: 14, color: AppColors.muted),
                        ),
                      ),
                      Expanded(
                        child: Text(name, style: AppText.body(size: 15)),
                      ),
                      Text(
                        "$qty $unit",
                        style: AppText.body(
                          size: 15,
                          weight: FontWeight.w700,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  Padding(
                    padding: const EdgeInsets.only(left: 26),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: share,
                        minHeight: 6,
                        color: color,
                        backgroundColor: AppColors.surface,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        );
      },
    );
  }
}
