import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:kitchen_order_mgmt_app/core/theme/app_theme.dart';

class SessionPaidCard extends StatelessWidget {
  final String sessionId; // Unique session id
  final List<QueryDocumentSnapshot> docs; // All orders of this session

  const SessionPaidCard({
    super.key,
    required this.sessionId,
    required this.docs,
  });

  @override
  Widget build(BuildContext context) {
    // Get table number from first order (all orders have same table)
    final firstData = docs.first.data() as Map<String, dynamic>;
    final tableNo = firstData['tableNumber'];

    // Map to combine same items across multiple orders
    Map<String, int> combined = {};

    // Total amount for the whole session
    double total = 0;

    for (var doc in docs) {
      final data = doc.data() as Map<String, dynamic>;
      final items = (data['items'] as List?) ?? [];

      for (var item in items) {
        final name = item['name'];
        final price = (item['price'] as num).toDouble();
        final qty = (item['quantity'] as num).toInt();

        // Combine quantity if item already exists
        combined[name] = (combined[name] ?? 0) + qty;

        // Add to session total
        total += price * qty;
      }
    }

    // ------------------------------------------------------------
    // UI Card
    // ------------------------------------------------------------
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text("Table $tableNo", style: AppText.display(size: 22)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.vegDeep,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  "PAID",
                  style: AppText.body(
                    size: 11,
                    weight: FontWeight.w700,
                    color: AppColors.vegSoft,
                    letterSpacing: 2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Combined item list
          ...combined.entries.map(
            (e) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text(
                "${e.key} × ${e.value}",
                style: AppText.body(size: 14, color: AppColors.textSoft),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Total paid amount
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              "₹${total.toStringAsFixed(0)}",
              style: AppText.display(size: 22, color: AppColors.vegSoft),
            ),
          ),
        ],
      ),
    );
  }
}
