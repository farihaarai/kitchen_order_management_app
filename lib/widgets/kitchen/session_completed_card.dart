import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:kitchen_order_mgmt_app/core/theme/app_theme.dart';
import 'package:kitchen_order_mgmt_app/services/kitchen_service.dart';

class SessionCompletedCard extends StatelessWidget {
  final String sessionId; // Unique session identifier
  final List<QueryDocumentSnapshot> docs; // All READY orders of this session

  const SessionCompletedCard({
    super.key,
    required this.sessionId,
    required this.docs,
  });

  @override
  Widget build(BuildContext context) {
    // All orders in this session belong to the same table
    final firstData = docs.first.data() as Map<String, dynamic>;
    final tableNo = firstData['tableNumber'];

    // ------------------------------------------------------------
    // Combine items from multiple orders
    // ------------------------------------------------------------
    Map<String, Map<String, dynamic>> combined = {};
    double total = 0;
    int orderCount = 0;

    for (var doc in docs) {
      final data = doc.data() as Map<String, dynamic>;

      final isRedo = data['isRedo'] ?? false;
      if (isRedo) continue; // skip redo orders
      orderCount++;

      final items = (data['items'] as List?) ?? [];

      for (var item in items) {
        final name = item['name'];
        final price = (item['price'] as num).toDouble();
        final qty = (item['quantity'] as num).toInt();

        if (combined.containsKey(name)) {
          combined[name]!['quantity'] += qty;
        } else {
          combined[name] = {'price': price, 'quantity': qty};
        }

        total += price * qty;
      }
    }

    final entries = combined.entries.toList();
    final visibleItems = entries.take(5).toList();
    final remaining = entries.length - visibleItems.length;

    // ------------------------------------------------------------
    // UI Card
    // ------------------------------------------------------------
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Container(
        color: AppColors.surfaceAlt,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(height: 4, color: AppColors.veg),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Table + session total
                    Row(
                      children: [
                        Text("Table $tableNo", style: AppText.display(size: 26)),
                        const Spacer(),
                        Text(
                          "₹${total.toStringAsFixed(0)}",
                          style: AppText.display(
                            size: 24,
                            color: AppColors.vegSoft,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "Session · $orderCount order${orderCount == 1 ? '' : 's'} ready",
                      style: AppText.body(size: 13, color: AppColors.muted),
                    ),
                    const SizedBox(height: 14),

                    // Combined item list
                    ...visibleItems.map((entry) {
                      final name = entry.key;
                      final qty = entry.value['quantity'];

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Text(
                          "$name × $qty",
                          style: AppText.body(
                            size: 15,
                            color: AppColors.textSoft,
                          ),
                        ),
                      );
                    }),

                    if (remaining > 0)
                      GestureDetector(
                        onTap: () {
                          _showFullSession(context, tableNo, combined);
                        },
                        child: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            "+$remaining more",
                            style: AppText.body(
                              weight: FontWeight.w700,
                              color: AppColors.accentSoft,
                            ),
                          ),
                        ),
                      ),

                    const Spacer(),

                    // ------------------------------------------------------------
                    // REDO AND MARK PAID BUTTONS
                    // ------------------------------------------------------------
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 50,
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.nonVeg,
                                side: const BorderSide(
                                  color: AppColors.nonVeg,
                                  width: 1.5,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              icon: const Icon(Icons.refresh_rounded, size: 18),
                              label: Text(
                                "Redo",
                                style: AppText.body(
                                  size: 15,
                                  weight: FontWeight.w700,
                                  color: AppColors.nonVeg,
                                ),
                              ),
                              onPressed: () {
                                _showRedoDialog(context, docs);
                              },
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: SizedBox(
                            height: 50,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.veg,
                                foregroundColor: AppColors.kitchenBg,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              icon: const Icon(Icons.payments_rounded, size: 18),
                              label: Text(
                                "Mark paid",
                                style: AppText.body(
                                  size: 15,
                                  weight: FontWeight.w700,
                                  color: AppColors.kitchenBg,
                                ),
                              ),
                              onPressed: () {
                                KitchenService().markSessionPaid(sessionId);
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFullSession(
    BuildContext context,
    int tableNo,
    Map<String, Map<String, dynamic>> combined,
  ) {
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (_) {
        return Dialog(
          insetPadding: const EdgeInsets.all(24),
          child: Container(
            padding: const EdgeInsets.all(22),
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                /// HEADER
                Row(
                  children: [
                    Text("Table $tableNo", style: AppText.display(size: 24)),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      color: AppColors.muted,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const Divider(),
                const SizedBox(height: 8),

                /// ITEM LIST
                ...combined.entries.map((entry) {
                  final name = entry.key;
                  final qty = entry.value['quantity'];

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 40,
                          child: Text(
                            "$qty×",
                            style: AppText.body(
                              size: 16,
                              weight: FontWeight.w700,
                              color: AppColors.accentSoft,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(name, style: AppText.body(size: 16)),
                        ),
                      ],
                    ),
                  );
                }),

                const SizedBox(height: 16),

                /// FOOTER BUTTON
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      "Close",
                      style: AppText.body(
                        weight: FontWeight.w700,
                        color: AppColors.kitchenBg,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showRedoDialog(BuildContext context, List<QueryDocumentSnapshot> docs) {
    Map<String, Map<String, dynamic>> combined = {};

    for (var doc in docs) {
      final data = doc.data() as Map<String, dynamic>;

      final isRedo = data['isRedo'] ?? false;
      if (isRedo) continue; // skip previous redo orders

      final items = (data['items'] as List?) ?? [];

      for (var item in items) {
        final name = item['name'];
        final qty = (item['quantity'] as num).toInt();
        final price = (item['price'] as num).toDouble();

        if (combined.containsKey(name)) {
          combined[name]!['quantity'] += qty;
        } else {
          combined[name] = {'name': name, 'price': price, 'quantity': qty};
        }
      }
    }

    final allItems = combined.values.toList();

    List<int> selected = List.generate(allItems.length, (_) => 0);

    showDialog(
      context: context,
      builder: (_) {
        return Dialog(
          child: Container(
            width: 500,
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("Select items to redo", style: AppText.display(size: 24)),

                const SizedBox(height: 20),

                StatefulBuilder(
                  builder: (context, setState) {
                    return SingleChildScrollView(
                      child: Column(
                        children: List.generate(allItems.length, (i) {
                          final item = allItems[i];

                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item['name'],
                                    style: AppText.body(size: 16),
                                  ),
                                ),

                                //  Minus Button
                                IconButton(
                                  icon: const Icon(
                                    Icons.remove_circle_outline_rounded,
                                    color: AppColors.nonVeg,
                                  ),
                                  onPressed: () {
                                    if (selected[i] > 0) {
                                      setState(() {
                                        selected[i]--;
                                      });
                                    }
                                  },
                                ),

                                SizedBox(
                                  width: 24,
                                  child: Text(
                                    "${selected[i]}",
                                    textAlign: TextAlign.center,
                                    style: AppText.body(
                                      size: 16,
                                      weight: FontWeight.w700,
                                    ),
                                  ),
                                ),

                                //  Plus Button
                                IconButton(
                                  icon: const Icon(
                                    Icons.add_circle_outline_rounded,
                                    color: AppColors.veg,
                                  ),
                                  onPressed: () {
                                    if (selected[i] < item['quantity']) {
                                      setState(() {
                                        selected[i]++;
                                      });
                                    }
                                  },
                                ),
                              ],
                            ),
                          );
                        }),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        "Cancel",
                        style: AppText.body(
                          weight: FontWeight.w700,
                          color: AppColors.muted,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: () async {
                        List<Map<String, dynamic>> redoItems = [];

                        for (int i = 0; i < allItems.length; i++) {
                          if (selected[i] > 0) {
                            redoItems.add({
                              'name': allItems[i]['name'],
                              'price': allItems[i]['price'],
                              'quantity': selected[i],
                            });
                          }
                        }

                        if (redoItems.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Select at least one item"),
                            ),
                          );
                          return;
                        }

                        final data = docs.first.data() as Map<String, dynamic>;

                        await KitchenService().createRedoOrder(
                          originalData: data,
                          redoItems: redoItems,
                        );

                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.nonVeg,
                        elevation: 0,
                      ),
                      child: Text(
                        "Send redo",
                        style: AppText.body(weight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
