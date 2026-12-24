import 'package:flutter/material.dart';
import 'package:kitchen_order_mgmt_app/core/theme/app_theme.dart';
import 'package:kitchen_order_mgmt_app/screens/kitchen/active_orders_tab.dart';
import 'package:kitchen_order_mgmt_app/screens/kitchen/completed_orders_tab.dart';
import 'package:kitchen_order_mgmt_app/screens/kitchen/paid_orders_tab.dart';
// Redo tab hidden for now (planned for next semester)
// import 'package:kitchen_order_mgmt_app/screens/kitchen/redo_orders_tab.dart';
import 'package:kitchen_order_mgmt_app/services/kitchen_service.dart';

// Main Kitchen Dashboard Screen
// Tabs:
// 1. Active Orders (pending + preparing)
// 2. Completed Sessions (ready)
// 3. Paid Sessions
// 4. Redo Orders

class KitchenScreen extends StatelessWidget {
  const KitchenScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3, // was 4 — Redo tab hidden for now
      child: Scaffold(
        backgroundColor: AppColors.kitchenBg,
        appBar: AppBar(
          backgroundColor: AppColors.kitchenBg,
          surfaceTintColor: Colors.transparent,
          foregroundColor: AppColors.text,
          automaticallyImplyLeading: false,
          toolbarHeight: 76,
          titleSpacing: 24,

          // Brand on the left
          title: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.restaurant_menu_rounded,
                  color: AppColors.kitchenBg,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text("Kitchen", style: AppText.display(size: 22)),
                  Text(
                    "ROYAL SPICE · DINEFLOW",
                    style: AppText.body(
                      size: 11,
                      weight: FontWeight.w700,
                      color: AppColors.muted,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Live clock on the right
          actions: const [_LiveClock(), SizedBox(width: 24)],

          // Pill-style tabs with live counts
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(64),
            child: Container(
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.line)),
              ),
              child: Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: AppColors.surfaceAlt,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: TabBar(
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  dividerColor: Colors.transparent,
                  indicatorSize: TabBarIndicatorSize.tab,
                  indicator: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  labelColor: AppColors.kitchenBg,
                  unselectedLabelColor: AppColors.textSoft,
                  labelStyle: AppText.body(size: 14, weight: FontWeight.w700),
                  unselectedLabelStyle: AppText.body(
                    size: 14,
                    weight: FontWeight.w500,
                  ),
                  labelPadding: const EdgeInsets.symmetric(horizontal: 18),
                  splashBorderRadius: BorderRadius.circular(10),
                  tabs: [
                    // Active = pending + preparing
                    StreamBuilder<int>(
                      stream: KitchenService().getActiveOrdersCount(),
                      builder: (context, snapshot) {
                        final count = snapshot.data ?? 0;
                        return Tab(text: "Active orders · $count");
                      },
                    ),

                    // Completed = sessions with READY orders
                    StreamBuilder<int>(
                      stream: KitchenService().getReadySessionsCount(),
                      builder: (context, snapshot) {
                        final count = snapshot.data ?? 0;
                        return Tab(text: "Completed sessions · $count");
                      },
                    ),

                    // Paid sessions
                    StreamBuilder<int>(
                      stream: KitchenService().getPaidSessionsCount(),
                      builder: (context, snapshot) {
                        final count = snapshot.data ?? 0;
                        return Tab(text: "Paid sessions · $count");
                      },
                    ),

                    // Redo orders — hidden for now
                    // StreamBuilder<int>(
                    //   stream: KitchenService().getRedoOrdersCount(null),
                    //   builder: (context, snapshot) {
                    //     final count = snapshot.data ?? 0;
                    //     return Tab(text: "Redo · $count");
                    //   },
                    // ),
                  ],
                ),
              ),
            ),
          ),
        ),

        body: const TabBarView(
          children: [
            ActiveOrdersTab(),
            CompletedOrdersTab(),
            PaidOrdersTab(),
            // RedoOrdersTab(), // hidden for now
          ],
        ),
      ),
    );
  }
}

/// Small clock in the kitchen header (updates every 20 seconds).
class _LiveClock extends StatelessWidget {
  const _LiveClock();

  String _format(DateTime t) {
    final hour = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final minute = t.minute.toString().padLeft(2, '0');
    final period = t.hour < 12 ? "AM" : "PM";
    return "$hour:$minute $period";
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DateTime>(
      stream: Stream.periodic(
        const Duration(seconds: 20),
        (_) => DateTime.now(),
      ),
      initialData: DateTime.now(),
      builder: (context, snapshot) {
        return Center(
          child: Text(
            _format(snapshot.data ?? DateTime.now()),
            style: AppText.mono(size: 18, color: AppColors.accentSoft),
          ),
        );
      },
    );
  }
}
