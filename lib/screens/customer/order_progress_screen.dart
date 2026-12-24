import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:kitchen_order_mgmt_app/core/theme/app_theme.dart';
import 'package:kitchen_order_mgmt_app/screens/customer/session_receipt_screen.dart';
import 'package:kitchen_order_mgmt_app/services/order_service.dart';

class OrderProgressScreen extends StatelessWidget {
  final int tableNo;

  const OrderProgressScreen({super.key, required this.tableNo});

  // Colour that represents each status
  Color _statusColor(String status) {
    if (status == 'preparing') return AppColors.accent;
    if (status == 'ready') return AppColors.veg;
    return AppColors.muted; // pending
  }

  String _statusLabel(String status) {
    if (status == 'pending') return "ORDER PLACED";
    if (status == 'preparing') return "PREPARING";
    if (status == 'ready') return "READY TO SERVE";
    return status.toUpperCase();
  }

  // How many of the 3 steps are reached: Placed(1) → Preparing(2) → Ready(3)
  int _stepReached(String status) {
    if (status == 'ready') return 3;
    if (status == 'preparing') return 2;
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.text,
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "TABLE $tableNo",
              style: AppText.body(
                size: 11,
                weight: FontWeight.w700,
                color: AppColors.accentSoft,
                letterSpacing: 3,
              ),
            ),
            Text("Your orders", style: AppText.display(size: 22)),
          ],
        ),
      ),
      body: StreamBuilder<List<QueryDocumentSnapshot>>(
        stream: OrderService().getActiveSessionOrders(tableNo),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          // -------- Active orders (status != paid) --------
          final activeDocs = snapshot.data!;

          if (activeDocs.isEmpty) {
            return Center(
              child: Text(
                "No active orders",
                style: AppText.body(size: 16, color: AppColors.muted),
              ),
            );
          }

          // ------- Separate normal & redo orders -------
          final normalOrders = activeDocs.where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return !(data['isRedo'] ?? false);
          }).toList();

          final redoOrders = activeDocs.where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return (data['isRedo'] ?? false);
          }).toList();

          // -------- Sort normal orders by orderNo --------
          normalOrders.sort((a, b) {
            final aNo = (a['orderNo'] ?? 0) as int;
            final bNo = (b['orderNo'] ?? 0) as int;
            return aNo.compareTo(bNo);
          });

          // -------- Sort redo orders by time --------
          redoOrders.sort((a, b) {
            final aTime = (a['time'] as Timestamp).toDate();
            final bTime = (b['time'] as Timestamp).toDate();
            return aTime.compareTo(bTime);
          });

          // combine lists
          final sortedDocs = [...normalOrders, ...redoOrders];

          return Column(
            children: [
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                      itemCount: sortedDocs.length + 1,
                      itemBuilder: (context, index) {
                        // Last row: how many of the 4 orders are used
                        if (index == sortedDocs.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Center(
                              child: Text(
                                "${normalOrders.length} of 4 orders used this visit",
                                style: AppText.body(
                                  size: 13,
                                  color: AppColors.muted,
                                ),
                              ),
                            ),
                          );
                        }

                        final data =
                            sortedDocs[index].data() as Map<String, dynamic>;
                        final status = (data['status'] ?? 'pending') as String;
                        final orderNo = data['orderNo'];
                        final items = (data['items'] as List?) ?? [];
                        final isRedo = data['isRedo'] ?? false;

                        // -------- Order total --------
                        double orderTotal = 0;
                        for (var item in items) {
                          orderTotal +=
                              (item['price'] as num).toDouble() *
                              (item['quantity'] as num).toInt();
                        }

                        final isFirstRedo =
                            isRedo && (index == normalOrders.length);

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (isFirstRedo)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(4, 8, 0, 10),
                                child: Text(
                                  "BEING REMADE",
                                  style: AppText.body(
                                    size: 12,
                                    weight: FontWeight.w700,
                                    color: AppColors.nonVeg,
                                    letterSpacing: 2,
                                  ),
                                ),
                              ),
                            _OrderStatusCard(
                              title: isRedo ? "Remake" : "Order #$orderNo",
                              isRedo: isRedo,
                              statusLabel: _statusLabel(status),
                              color: _statusColor(status),
                              stepReached: _stepReached(status),
                              itemsText: items
                                  .map(
                                    (item) =>
                                        "${item['name']} × ${(item['quantity'] as num).toInt()}",
                                  )
                                  .join("  ·  "),
                              totalText: isRedo
                                  ? null
                                  : "₹${orderTotal.toStringAsFixed(0)}",
                            ),
                            const SizedBox(height: 14),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),

              // -------- Session Total Bar --------
              StreamBuilder<double>(
                stream: OrderService().getSessionTotal(tableNo),
                builder: (context, totalSnapshot) {
                  final total = totalSnapshot.data ?? 0;

                  return SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                      child: Center(
                        heightFactor: 1,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 600),
                          child: SizedBox(
                            width: double.infinity,
                            height: 58,
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        SessionReceiptScreen(tableNo: tableNo),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.accent,
                                foregroundColor: AppColors.bg,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: Text(
                                "View total bill · ₹${total.toStringAsFixed(0)}",
                                style: AppText.body(
                                  size: 16,
                                  weight: FontWeight.w700,
                                  color: AppColors.bg,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

/// One order with its status pill and the Placed → Preparing → Ready steps.
class _OrderStatusCard extends StatelessWidget {
  final String title;
  final bool isRedo;
  final String statusLabel;
  final Color color;
  final int stepReached;
  final String itemsText;
  final String? totalText;

  const _OrderStatusCard({
    required this.title,
    required this.isRedo,
    required this.statusLabel,
    required this.color,
    required this.stepReached,
    required this.itemsText,
    required this.totalText,
  });

  @override
  Widget build(BuildContext context) {
    const steps = ["Placed", "Preparing", "Ready"];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isRedo ? AppColors.nonVeg : color,
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Text(title, style: AppText.display(size: 20)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  statusLabel,
                  style: AppText.body(
                    size: 11,
                    weight: FontWeight.w700,
                    color: color == AppColors.muted ? AppColors.textSoft : color,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Step dots and lines
          Row(
            children: List.generate(5, (i) {
              if (i.isOdd) {
                // line between step (i-1)/2 and (i+1)/2
                final reached = stepReached > (i + 1) ~/ 2;
                return Expanded(
                  child: Container(
                    height: 3,
                    color: reached ? color : AppColors.lineSoft,
                  ),
                );
              }
              final stepIndex = i ~/ 2; // 0,1,2
              final done = stepIndex < stepReached - 1 || stepReached == 3;
              final current = stepIndex == stepReached - 1 && stepReached < 3;
              return _StepDot(color: color, done: done, current: current);
            }),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(3, (i) {
              final active = i == stepReached - 1;
              return Text(
                steps[i],
                style: AppText.body(
                  size: 12,
                  weight: active ? FontWeight.w700 : FontWeight.w400,
                  color: active ? AppColors.text : AppColors.muted,
                ),
              );
            }),
          ),
          const SizedBox(height: 14),

          // Items + total
          Text(
            itemsText,
            style: AppText.body(
              size: 14,
              color: AppColors.textSoft,
              height: 1.5,
            ),
          ),
          if (totalText != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                totalText!,
                style: AppText.display(
                  size: 18,
                  weight: FontWeight.w500,
                  color: AppColors.accentSoft,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StepDot extends StatelessWidget {
  final Color color;
  final bool done;
  final bool current;

  const _StepDot({
    required this.color,
    required this.done,
    required this.current,
  });

  @override
  Widget build(BuildContext context) {
    if (done) {
      return Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        child: const Icon(Icons.check_rounded, size: 18, color: AppColors.bg),
      );
    }
    if (current) {
      return Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: AppColors.bg,
          shape: BoxShape.circle,
          border: Border.all(color: color, width: 3),
          boxShadow: [
            BoxShadow(color: color.withValues(alpha: 0.3), spreadRadius: 5),
          ],
        ),
      );
    }
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        color: AppColors.bg,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.lineSoft, width: 2),
      ),
    );
  }
}
