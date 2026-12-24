import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:kitchen_order_mgmt_app/core/theme/app_theme.dart';
import 'package:kitchen_order_mgmt_app/services/kitchen_service.dart';
import 'package:kitchen_order_mgmt_app/widgets/kitchen/kitchen_empty_state.dart';
import 'package:kitchen_order_mgmt_app/widgets/kitchen/session_completed_card.dart';

class CompletedOrdersTab extends StatelessWidget {
  const CompletedOrdersTab({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Map<String, List<QueryDocumentSnapshot>>>(
      stream: KitchenService().getReadySessions(),

      builder: (context, snapshot) {
        // If there is any error
        if (snapshot.hasError) {
          return Center(
            child: Text(
              "Error: ${snapshot.error}",
              style: AppText.body(color: AppColors.nonVeg),
            ),
          );
        }

        // If no data or no ready sessions
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const KitchenEmptyState(
            icon: Icons.room_service_outlined,
            title: "No tables waiting for the bill",
            subtitle: "When a table's food is ready, its session shows up here.",
          );
        }

        // Data format: { sessionId : [orderDocs] }
        final sessionList = snapshot.data!.entries.toList();

        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(28, 20, 28, 28),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 440,
            mainAxisExtent: 360,
            crossAxisSpacing: 20,
            mainAxisSpacing: 20,
          ),
          itemCount: sessionList.length,
          itemBuilder: (context, index) {
            final sessionId = sessionList[index].key;
            final docs = sessionList[index].value;

            return SessionCompletedCard(sessionId: sessionId, docs: docs);
          },
        );
      },
    );
  }
}
