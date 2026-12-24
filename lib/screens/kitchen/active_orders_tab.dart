import 'package:audioplayers/audioplayers.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:kitchen_order_mgmt_app/core/theme/app_theme.dart';
import 'package:kitchen_order_mgmt_app/services/kitchen_service.dart';
import 'package:kitchen_order_mgmt_app/widgets/kitchen/kitchen_empty_state.dart';
import 'package:kitchen_order_mgmt_app/widgets/kitchen/order_card.dart';

class ActiveOrdersTab extends StatefulWidget {
  const ActiveOrdersTab({super.key});

  @override
  State<ActiveOrdersTab> createState() => _ActiveOrdersTabState();
}

class _ActiveOrdersTabState extends State<ActiveOrdersTab> {
  final AudioPlayer player = AudioPlayer();

  int _previousOrderCount = 0;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      // Listen to active orders in real-time
      stream: KitchenService().getActiveOrdersStream(),

      builder: (context, snapshot) {
        // If any error occurs while fetching data
        if (snapshot.hasError) {
          return Center(
            child: Text(
              "Error: ${snapshot.error}",
              style: AppText.body(color: AppColors.nonVeg),
            ),
          );
        }

        // Show loading indicator while data is loading
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        // List of active order documents
        final orders = snapshot.data!.docs.toList();

        orders.sort((a, b) {
          final aData = a.data() as Map<String, dynamic>;
          final bData = b.data() as Map<String, dynamic>;

          final aRedo = (aData['isRedo'] ?? false) == true;
          final bRedo = (bData['isRedo'] ?? false) == true;

          if (aRedo && !bRedo) return -1;
          if (!aRedo && bRedo) return 1;

          final ta = (a['time'] as Timestamp).toDate();
          final tb = (b['time'] as Timestamp).toDate();

          return tb.compareTo(ta);
        });

        // play sound when new order arrives
        if (orders.length > _previousOrderCount) {
          final newest = orders.first.data() as Map<String, dynamic>;
          final isRedo = newest['isRedo'] ?? false;

          if (isRedo) {
            player.play(AssetSource('sounds/redo.mp3'));
          } else {
            player.play(AssetSource('sounds/order.mp3'));
          }
        }

        // update count
        _previousOrderCount = orders.length;

        // If no active orders
        if (orders.isEmpty) {
          return const KitchenEmptyState(
            icon: Icons.soup_kitchen_outlined,
            title: "No active orders",
            subtitle: "New orders from the tables appear here with a sound.",
          );
        }

        // Split into the two board columns
        final newOrders = orders
            .where((d) => (d.data() as Map<String, dynamic>)['status'] == 'pending')
            .toList();
        final preparingOrders = orders
            .where(
              (d) => (d.data() as Map<String, dynamic>)['status'] == 'preparing',
            )
            .toList();

        return LayoutBuilder(
          builder: (context, constraints) {
            // Wide screen: two columns side by side
            if (constraints.maxWidth >= 900) {
              return Padding(
                padding: const EdgeInsets.fromLTRB(28, 20, 28, 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _BoardColumn(
                        label: "NEW",
                        color: AppColors.accent,
                        docs: newOrders,
                      ),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      child: _BoardColumn(
                        label: "PREPARING",
                        color: AppColors.amber,
                        docs: preparingOrders,
                      ),
                    ),
                  ],
                ),
              );
            }

            // Narrow screen: one list with section headers
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                _ColumnHeader(
                  label: "NEW",
                  color: AppColors.accent,
                  count: newOrders.length,
                ),
                const SizedBox(height: 12),
                ...newOrders.map(
                  (d) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: OrderCard(key: ValueKey(d.id), doc: d),
                  ),
                ),
                const SizedBox(height: 10),
                _ColumnHeader(
                  label: "PREPARING",
                  color: AppColors.amber,
                  count: preparingOrders.length,
                ),
                const SizedBox(height: 12),
                ...preparingOrders.map(
                  (d) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: OrderCard(key: ValueKey(d.id), doc: d),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _BoardColumn extends StatelessWidget {
  final String label;
  final Color color;
  final List<QueryDocumentSnapshot> docs;

  const _BoardColumn({
    required this.label,
    required this.color,
    required this.docs,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ColumnHeader(label: label, color: color, count: docs.length),
        const SizedBox(height: 14),
        Expanded(
          child: docs.isEmpty
              ? Container(
                  height: 120,
                  alignment: Alignment.topCenter,
                  padding: const EdgeInsets.only(top: 30),
                  child: Text(
                    "Nothing here",
                    style: AppText.body(color: AppColors.muted),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.only(bottom: 24),
                  itemCount: docs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    final d = docs[index];
                    return OrderCard(key: ValueKey(d.id), doc: d);
                  },
                ),
        ),
      ],
    );
  }
}

class _ColumnHeader extends StatelessWidget {
  final String label;
  final Color color;
  final int count;

  const _ColumnHeader({
    required this.label,
    required this.color,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: color.withValues(alpha: 0.25), spreadRadius: 5),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Text(
          label,
          style: AppText.body(
            size: 15,
            weight: FontWeight.w700,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(width: 10),
        Text("$count", style: AppText.body(size: 15, color: AppColors.muted)),
      ],
    );
  }
}
