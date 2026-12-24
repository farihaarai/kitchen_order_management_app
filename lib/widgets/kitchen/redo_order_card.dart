import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:kitchen_order_mgmt_app/core/theme/app_theme.dart';

class RedoOrderCard extends StatelessWidget {
  final QueryDocumentSnapshot doc;

  const RedoOrderCard({super.key, required this.doc});

  @override
  Widget build(BuildContext context) {
    final data = doc.data() as Map<String, dynamic>;

    final tableNumber = (data['tableNumber'] as num?)?.toInt() ?? 0;
    final status = (data['status'] ?? '').toString();

    final items = (data['items'] as List?) ?? [];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.nonVeg.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text("Table $tableNumber", style: AppText.display(size: 22)),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.nonVeg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  "REDO",
                  style: AppText.body(size: 11, weight: FontWeight.w700),
                ),
              ),
              const Spacer(),
              Text(
                status.toUpperCase(),
                style: AppText.body(
                  size: 12,
                  weight: FontWeight.w700,
                  color: AppColors.muted,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          ...items.map((item) {
            final qty = (item['quantity'] as num?)?.toInt() ?? 0;

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Text(
                "${item['name']} × $qty",
                style: AppText.body(size: 15, color: AppColors.textSoft),
              ),
            );
          }),
        ],
      ),
    );
  }
}
