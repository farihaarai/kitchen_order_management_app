import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:kitchen_order_mgmt_app/services/kitchen_service.dart';
import 'package:kitchen_order_mgmt_app/widgets/kitchen/kitchen_empty_state.dart';
import 'package:kitchen_order_mgmt_app/widgets/kitchen/redo_order_card.dart';

class RedoOrdersTab extends StatelessWidget {
  const RedoOrdersTab({super.key});

  @override
  Widget build(BuildContext context) {
    const empty = KitchenEmptyState(
      icon: Icons.refresh_rounded,
      title: "No redo orders",
      subtitle: "Dishes sent back for a remake are listed here.",
    );

    return StreamBuilder<QuerySnapshot>(
      stream: KitchenService().getRedoOrdersStream(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return empty;
        }

        final docs = snapshot.data!.docs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          return data['isRedo'] == true;
        }).toList();

        docs.sort((a, b) {
          final ta = (a['time'] as Timestamp).toDate();
          final tb = (b['time'] as Timestamp).toDate();
          return tb.compareTo(ta); // newest first
        });

        if (docs.isEmpty) {
          return empty;
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            final available = constraints.maxWidth - 56;
            final cardWidth = available < 400 ? available : 400.0;

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(28, 20, 28, 28),
              child: Wrap(
                spacing: 20,
                runSpacing: 20,
                children: docs
                    .map(
                      (doc) => SizedBox(
                        width: cardWidth,
                        child: RedoOrderCard(doc: doc),
                      ),
                    )
                    .toList(),
              ),
            );
          },
        );
      },
    );
  }
}
