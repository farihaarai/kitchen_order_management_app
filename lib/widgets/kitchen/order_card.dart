import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:kitchen_order_mgmt_app/core/theme/app_theme.dart';
import 'package:kitchen_order_mgmt_app/services/kitchen_service.dart';

class OrderCard extends StatefulWidget {
  final QueryDocumentSnapshot doc;
  final bool isCompleted;
  const OrderCard({super.key, this.isCompleted = false, required this.doc});

  @override
  State<OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<OrderCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  Timer? _ticker; // refreshes the "x min" waiting time

  @override
  void initState() {
    super.initState();

    final data = widget.doc.data() as Map<String, dynamic>;
    final isRedo = data['isRedo'] ?? false;

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _animation = Tween<double>(begin: 1, end: 4).animate(_controller);

    if (isRedo) {
      _controller.repeat(reverse: true); // blinking border
    }

    _ticker = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _controller.dispose();
    super.dispose();
  }

  // Top stripe colour for each status
  Color _statusColor(String status) {
    if (status == 'pending') return AppColors.accent;
    if (status == 'preparing') return AppColors.amber;
    if (status == 'ready') return AppColors.veg;
    return AppColors.muted;
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.doc.data() as Map<String, dynamic>;
    final docId = widget.doc.id;
    final status = (data['status'] ?? 'pending').toString();
    final tableNumber = (data['tableNumber'] as num?)?.toInt() ?? 0;
    final orderNo = data['orderNo'];
    final isRedo = (data['isRedo'] ?? false) == true;

    final items = (data['items'] as List?) ?? [];
    final visibleItems = items.take(5).toList();
    final remaining = items.length - visibleItems.length;

    final Timestamp? ts = data['time'] is Timestamp
        ? data['time'] as Timestamp
        : null;
    final DateTime? time = ts?.toDate();
    final waitingMins = time == null
        ? 0
        : DateTime.now().difference(time).inMinutes;
    final isLate = waitingMins >= 10;

    final statusColor = _statusColor(status);
    final qtyColor = status == 'preparing'
        ? AppColors.amberSoft
        : AppColors.accentSoft;

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            border: isRedo
                ? Border.all(color: AppColors.nonVeg, width: _animation.value)
                : null,
            borderRadius: BorderRadius.circular(20),
          ),
          child: child,
        );
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Container(
        color: AppColors.surfaceAlt,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Status stripe
            Container(height: 4, color: statusColor),
            Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: table + waiting time
            Row(
              children: [
                Text("Table $tableNumber", style: AppText.display(size: 26)),
                const SizedBox(width: 10),
                if (isRedo)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.nonVeg,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.refresh_rounded,
                          color: AppColors.text,
                          size: 13,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          "REDO",
                          style: AppText.body(
                            size: 11,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: isLate ? AppColors.nonVeg : Colors.transparent,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    minutesAgo(time),
                    style: AppText.mono(
                      size: 14,
                      color: isLate ? AppColors.kitchenBg : qtyColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              isRedo
                  ? "Remake for this table"
                  : "Order #${orderNo ?? '-'}  ·  ${time != null ? "${time.hour}:${time.minute.toString().padLeft(2, '0')}" : "--:--"}",
              style: AppText.body(size: 13, color: AppColors.muted),
            ),
            const SizedBox(height: 14),

            // Items in order
            ...visibleItems.map((item) {
              final qty = (item['quantity'] as num?)?.toInt() ?? 0;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 34,
                      child: Text(
                        "$qty×",
                        style: AppText.body(
                          size: 16,
                          weight: FontWeight.w700,
                          color: qtyColor,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        "${item['name']}",
                        style: AppText.body(size: 16),
                      ),
                    ),
                  ],
                ),
              );
            }),

            if (remaining > 0)
              GestureDetector(
                onTap: () => _showFullOrder(context, tableNumber, items),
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

            const SizedBox(height: 16),

            // ACTIVE TAB BUTTONS
            if (!widget.isCompleted && status == 'pending')
              _CardButton(
                label: "Start preparing",
                filled: true,
                color: AppColors.accent,
                onPressed: () {
                  KitchenService().updateOrderStatus(docId, 'preparing');
                },
              )
            else if (!widget.isCompleted && status == 'preparing')
              _CardButton(
                label: "Mark ready",
                filled: false,
                color: AppColors.amber,
                textColor: AppColors.amberSoft,
                onPressed: () {
                  KitchenService().updateOrderStatus(docId, 'ready');
                },
              )
            // COMPLETED TAB BUTTON
            else if (widget.isCompleted && status == 'ready')
              _CardButton(
                label: "Mark paid",
                filled: true,
                color: AppColors.veg,
                onPressed: () {
                  KitchenService().updateOrderStatus(docId, 'paid');
                },
              ),
          ],
        ),
            ),
          ],
        ),
        ),
      ),
    );
  }

  void _showFullOrder(BuildContext context, int tableNumber, List items) {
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
                    Text("Table $tableNumber", style: AppText.display(size: 24)),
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
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      children: items.map((item) {
                        final qty = (item['quantity'] as num?)?.toInt() ?? 0;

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
                                child: Text(
                                  item['name'],
                                  style: AppText.body(size: 16),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                /// CLOSE BUTTON
                _CardButton(
                  label: "Close",
                  filled: true,
                  color: AppColors.accent,
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CardButton extends StatelessWidget {
  final String label;
  final bool filled;
  final Color color;
  final Color? textColor;
  final VoidCallback onPressed;

  const _CardButton({
    required this.label,
    required this.filled,
    required this.color,
    required this.onPressed,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );
    final text = Text(
      label,
      style: AppText.body(
        size: 15,
        weight: FontWeight.w700,
        color: filled ? AppColors.kitchenBg : (textColor ?? color),
      ),
    );

    return SizedBox(
      width: double.infinity,
      height: 50,
      child: filled
          ? ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: color,
                elevation: 0,
                shape: shape,
              ),
              child: text,
            )
          : OutlinedButton(
              onPressed: onPressed,
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: color, width: 1.5),
                shape: shape,
              ),
              child: text,
            ),
    );
  }
}
