import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:kitchen_order_mgmt_app/services/kitchen_service.dart';
import 'package:kitchen_order_mgmt_app/widgets/kitchen/kitchen_empty_state.dart';
import 'package:kitchen_order_mgmt_app/widgets/kitchen/session_paid_card.dart';

class PaidOrdersTab extends StatelessWidget {
  const PaidOrdersTab({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Map<String, List<QueryDocumentSnapshot>>>(
      // Listen to paid sessions in real-time
      stream: KitchenService().getPaidSessions(),

      builder: (context, snapshot) {
        // If no data OR no paid sessions
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const KitchenEmptyState(
            icon: Icons.receipt_long_outlined,
            title: "No paid sessions yet",
            subtitle: "Tables marked as paid are listed here.",
          );
        }

        // Map format: { sessionId : [orderDocs] }
        final sessionList = snapshot.data!.entries.toList();

        return LayoutBuilder(
          builder: (context, constraints) {
            // 400px cards on wide screens, full width on phones
            final available = constraints.maxWidth - 56;
            final cardWidth = available < 400 ? available : 400.0;

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(28, 20, 28, 28),
              child: Wrap(
                spacing: 20,
                runSpacing: 20,
                children: sessionList.map((entry) {
                  return SizedBox(
                    width: cardWidth,
                    child: SessionPaidCard(
                      sessionId: entry.key,
                      docs: entry.value,
                    ),
                  );
                }).toList(),
              ),
            );
          },
        );
      },
    );
  }
}
