import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'package:flutter/material.dart';
import 'package:kitchen_order_mgmt_app/core/theme/app_theme.dart';
import 'package:kitchen_order_mgmt_app/models/cart_item.dart';
import 'package:kitchen_order_mgmt_app/models/order.dart';
import 'package:kitchen_order_mgmt_app/services/cart_service.dart';
import 'package:kitchen_order_mgmt_app/services/order_service.dart';
import 'package:kitchen_order_mgmt_app/widgets/common/veg_mark.dart';

class OrderSummaryScreen extends StatefulWidget {
  final List<CartItem> cartItems;
  final int tableNo;

  const OrderSummaryScreen({
    super.key,
    required this.cartItems,
    required this.tableNo,
  });

  @override
  State<OrderSummaryScreen> createState() => _OrderSummaryScreenState();
}

class _OrderSummaryScreenState extends State<OrderSummaryScreen> {
  Future<bool> confirmPlaceOrder() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Send to the kitchen?"),
          content: const Text(
            "Your order will go straight to the kitchen and you can follow it live.",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(
                "Not yet",
                style: AppText.body(
                  weight: FontWeight.w700,
                  color: AppColors.muted,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: AppColors.bg,
                elevation: 0,
              ),
              child: Text(
                "Place order",
                style: AppText.body(
                  weight: FontWeight.w700,
                  color: AppColors.bg,
                ),
              ),
            ),
          ],
        );
      },
    );
    return result ?? false;
  }

  // Calculate total price of current cart
  double getTotalAmount() {
    double total = 0;
    for (var cartItem in widget.cartItems) {
      total += cartItem.item.price * cartItem.quantity;
    }
    return total;
  }

  bool _isPlacing = false; // Prevent multiple clicks

  void clearCart() async {
    final confirm = await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Clear cart?"),
          content: const Text("Remove all items from the table cart?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(
                "Cancel",
                style: AppText.body(
                  weight: FontWeight.w700,
                  color: AppColors.muted,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.nonVeg,
                foregroundColor: AppColors.text,
                elevation: 0,
              ),
              child: Text(
                "Clear",
                style: AppText.body(weight: FontWeight.w700),
              ),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      await CartService().clearCart(widget.tableNo);

      if (mounted) {
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final itemCount = widget.cartItems.fold<int>(
      0,
      (sum, c) => sum + c.quantity,
    );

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
              "TABLE ${widget.tableNo}",
              style: AppText.body(
                size: 11,
                weight: FontWeight.w700,
                color: AppColors.accentSoft,
                letterSpacing: 3,
              ),
            ),
            Text("Your order", style: AppText.display(size: 22)),
          ],
        ),
        actions: [
          IconButton(
            onPressed: clearCart,
            icon: const Icon(Icons.delete_outline_rounded),
            tooltip: "Clear cart",
            color: AppColors.muted,
          ),
          const SizedBox(width: 8),
        ],
      ),

      // ---------------- Order Items ----------------
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                  itemCount: widget.cartItems.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = widget.cartItems[index];
                    final itemTotal = item.item.price * item.quantity;

                    return Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.asset(
                              item.item.image,
                              width: 56,
                              height: 56,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    VegMark(type: item.item.type, size: 12),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        item.item.name,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppText.body(
                                          size: 15,
                                          weight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "${item.quantity} × ₹${item.item.price.toStringAsFixed(0)}",
                                  style: AppText.body(
                                    size: 13,
                                    color: AppColors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            "₹${itemTotal.toStringAsFixed(0)}",
                            style: AppText.display(
                              size: 18,
                              weight: FontWeight.w500,
                              color: AppColors.accentSoft,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              // Total section
              Container(
                margin: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.line),
                ),
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Order total",
                          style: AppText.body(
                            size: 13,
                            color: AppColors.muted,
                          ),
                        ),
                        Text(
                          "$itemCount item${itemCount == 1 ? '' : 's'}",
                          style: AppText.body(
                            size: 13,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      "₹${getTotalAmount().toStringAsFixed(0)}",
                      style: AppText.display(size: 30),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),

      // ---------------- Bottom Button ----------------
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: SizedBox(
                height: 58,
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isPlacing
                      ? null
                      : () async {
                          bool confirmed = await confirmPlaceOrder();
                          if (confirmed) {
                            placeOrder();
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: AppColors.bg,
                    disabledBackgroundColor: AppColors.accentDeep,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _isPlacing
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: AppColors.text,
                            strokeWidth: 2.5,
                          ),
                        )
                      : Text(
                          "Place order · ₹${getTotalAmount().toStringAsFixed(0)}",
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
      ),
    );
  }

  // Handles session logic and saves order to Firestore
  void placeOrder() async {
    if (_isPlacing) return;
    if (widget.cartItems.isEmpty) return;

    setState(() {
      _isPlacing = true;
    });

    try {
      final firestore = FirebaseFirestore.instance;

      // Get all orders for this table
      final snapshot = await firestore
          .collection('orders')
          .where('tableNumber', isEqualTo: widget.tableNo)
          .get();

      // Active orders = status not paid (same session) && not a redo order
      final activeOrders = snapshot.docs.where((doc) {
        final status = doc['status'];
        final isRedo = doc.data()['isRedo'] ?? false;

        return status != 'paid' && isRedo == false;
      }).toList();

      String sessionId;
      int orderNo;

      if (activeOrders.isEmpty) {
        // Start new session
        sessionId =
            "t${widget.tableNo}_${DateTime.now().millisecondsSinceEpoch}";
        orderNo = 1;
      } else {
        // Continue existing session
        sessionId = activeOrders.first['sessionId'];
        orderNo = activeOrders.length + 1;

        // Allow maximum 4 orders per session
        if (orderNo > 4) {
          setState(() {
            _isPlacing = false;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Maximum 4 orders allowed")),
          );
          return;
        }
      }

      final order = Order(
        id: DateTime.now().toString(),
        tableNumber: widget.tableNo,
        items: widget.cartItems,
        time: DateTime.now(),
        sessionId: sessionId,
        orderNo: orderNo,
      );

      await OrderService().addOrder(order);
      await CartService().clearCart(widget.tableNo);

      Navigator.pop(context, true);
    } catch (e) {
      setState(() {
        _isPlacing = false;
      });
    }
  }
}
