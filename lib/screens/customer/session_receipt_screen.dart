import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:kitchen_order_mgmt_app/core/theme/app_theme.dart';
import 'package:kitchen_order_mgmt_app/services/order_service.dart';

class SessionReceiptScreen extends StatelessWidget {
  final int tableNo; // Table number for which receipt is shown

  const SessionReceiptScreen({super.key, required this.tableNo});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.text,
        titleSpacing: 0,
        title: Text("Your bill", style: AppText.display(size: 22)),
      ),

      // Listen to this session's orders in real-time
      body: StreamBuilder<List<QueryDocumentSnapshot>>(
        stream: OrderService().getSessionOrders(tableNo),

        builder: (context, snapshot) {
          // Show loading while data is fetching
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final orders = snapshot.data!;

          // sort orders by orderNo
          orders.sort((a, b) {
            final aData = a.data() as Map<String, dynamic>;
            final bData = b.data() as Map<String, dynamic>;

            final aNo = (aData['orderNo'] ?? 0) as int;
            final bNo = (bData['orderNo'] ?? 0) as int;

            return aNo.compareTo(bNo);
          });

          // If no active session (all orders paid)
          if (orders.isEmpty) {
            return Center(
              child: Text(
                "No active session",
                style: AppText.body(size: 16, color: AppColors.muted),
              ),
            );
          }

          // Calculate total amount
          double total = 0;

          for (var doc in orders) {
            final data = doc.data() as Map<String, dynamic>;
            final items = (data['items'] as List?) ?? [];

            for (var item in items) {
              total +=
                  (item['price'] as num).toDouble() *
                  (item['quantity'] as num).toInt();
            }
          }

          // ------------------------------------------------------------
          // Receipt UI
          // ------------------------------------------------------------
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            child: Center(
              child: ConstrainedBox(
                // Limit width for web/tablet
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  children: [
                    ClipPath(
                      clipper: _ZigZagBottomClipper(),
                      child: Container(
                        width: double.infinity,
                        color: AppColors.paper,
                        padding: const EdgeInsets.fromLTRB(22, 24, 22, 34),
                        child: Column(
                          children: [
                            // Restaurant title
                            Text(
                              "ROYAL SPICE",
                              style: AppText.display(
                                size: 26,
                                color: AppColors.paperInk,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "TABLE $tableNo · ${orders.length} ORDER${orders.length == 1 ? '' : 'S'}",
                              style: AppText.mono(
                                size: 12,
                                color: AppColors.paperMuted,
                              ),
                            ),
                            const SizedBox(height: 16),
                            const _DashedLine(),

                            // ------------------------------------------------
                            // Items, grouped by order
                            // ------------------------------------------------
                            ...orders.map((doc) {
                              final data = doc.data() as Map<String, dynamic>;
                              final orderNo = data['orderNo'];
                              final items = (data['items'] as List?) ?? [];

                              return Padding(
                                padding: const EdgeInsets.only(top: 14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "ORDER #$orderNo",
                                      style: AppText.mono(
                                        size: 11,
                                        color: AppColors.paperMuted,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    ...items.map((item) {
                                      final name = item['name'];
                                      final price = (item['price'] as num)
                                          .toDouble();
                                      final qty = (item['quantity'] as num)
                                          .toInt();
                                      final itemTotal = price * qty;

                                      return Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 4,
                                        ),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                "$name × $qty",
                                                style: AppText.mono(size: 14),
                                              ),
                                            ),
                                            Text(
                                              itemTotal.toStringAsFixed(0),
                                              style: AppText.mono(size: 14),
                                            ),
                                          ],
                                        ),
                                      );
                                    }),
                                  ],
                                ),
                              );
                            }),

                            const SizedBox(height: 16),
                            const _DashedLine(),
                            const SizedBox(height: 14),

                            // Total amount
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text(
                                  "TOTAL",
                                  style: AppText.body(
                                    size: 15,
                                    weight: FontWeight.w700,
                                    color: AppColors.paperInk,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  "₹${total.toStringAsFixed(0)}",
                                  style: AppText.display(
                                    size: 34,
                                    color: AppColors.paperInk,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),

                            // "Awaiting payment" stamp
                            Transform.rotate(
                              angle: -0.07,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: const Color(0xFFC2410C),
                                    width: 2.5,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  "AWAITING PAYMENT",
                                  style: AppText.body(
                                    size: 14,
                                    weight: FontWeight.w700,
                                    color: const Color(0xFFC2410C),
                                    letterSpacing: 3,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Payment instruction
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_outline_rounded,
                            color: AppColors.accentSoft,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              "Please pay at the counter. Your bill updates live as you order more. Thank you!",
                              style: AppText.body(
                                size: 14,
                                color: AppColors.textSoft,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Torn-paper zig-zag along the bottom of the receipt.
class _ZigZagBottomClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    const tooth = 14.0;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height - tooth / 2);

    double x = size.width;
    bool down = true;
    while (x > 0) {
      x -= tooth / 2;
      path.lineTo(
        x < 0 ? 0 : x,
        down ? size.height : size.height - tooth / 2,
      );
      down = !down;
    }
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _DashedLine extends StatelessWidget {
  const _DashedLine();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final count = (constraints.maxWidth / 9).floor();
        return Row(
          children: List.generate(
            count,
            (_) => Expanded(
              child: Container(
                height: 1.5,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                color: const Color(0xFFBBA99B),
              ),
            ),
          ),
        );
      },
    );
  }
}
