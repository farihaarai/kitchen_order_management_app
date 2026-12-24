import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:kitchen_order_mgmt_app/core/data/category_data.dart';
import 'package:kitchen_order_mgmt_app/core/data/menu_data.dart';
import 'package:kitchen_order_mgmt_app/core/theme/app_theme.dart';
import 'package:kitchen_order_mgmt_app/enums/food_type.dart';
import 'package:kitchen_order_mgmt_app/enums/menu_category.dart';
import 'package:kitchen_order_mgmt_app/models/cart_item.dart';
import 'package:kitchen_order_mgmt_app/screens/customer/order_progress_screen.dart';
import 'package:kitchen_order_mgmt_app/screens/customer/order_summary_screen.dart';
import 'package:kitchen_order_mgmt_app/services/cart_service.dart';
import 'package:kitchen_order_mgmt_app/services/order_service.dart';
import 'package:kitchen_order_mgmt_app/widgets/customer/category_selector.dart';
import 'package:kitchen_order_mgmt_app/widgets/customer/menu_item_tile.dart';

class CustomerScreen extends StatefulWidget {
  final int tableNo;
  const CustomerScreen({super.key, required this.tableNo});

  @override
  State<CustomerScreen> createState() => _CustomerScreenState();
}

class _CustomerScreenState extends State<CustomerScreen> {
  // ignore: unused_field
  List<CartItem> _lastOrderItems = [];
  // ignore: unused_field
  DateTime? _lastOrderTime;
  MenuCategory _selectedCategory = MenuCategory.starters;
  FoodType? _selectedFoodType;
  final _scrollController = ScrollController();

  static const double _heroHeight = 250;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // Scroll back to the top of the dish list (just below the hero) on category change
  void _scrollToListTop() {
    if (!_scrollController.hasClients) return;
    final collapsed = _heroHeight - kToolbarHeight;
    if (_scrollController.offset > collapsed) {
      _scrollController.jumpTo(collapsed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryTitle = categoryItems
        .firstWhere((c) => c.category == _selectedCategory)
        .title;

    final filteredItems = menuItems.where((item) {
      final categoryMatch = item.category == _selectedCategory;
      final typeMatch = _selectedFoodType == null
          ? true
          : item.type == _selectedFoodType;
      return categoryMatch && typeMatch;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        children: [
          CustomScrollView(
            controller: _scrollController,
            slivers: [
              // ---------------- Hero header ----------------
              SliverAppBar(
                pinned: true,
                expandedHeight: _heroHeight,
                backgroundColor: AppColors.bg,
                surfaceTintColor: Colors.transparent,
                foregroundColor: AppColors.text,
                titleSpacing: 4,
                title: Text(
                  "ROYAL SPICE",
                  style: AppText.body(
                    size: 13,
                    weight: FontWeight.w700,
                    color: AppColors.accentSoft,
                    letterSpacing: 3,
                  ),
                ),
                actions: [
                  Container(
                    margin: const EdgeInsets.only(right: 16),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      "Table ${widget.tableNo}",
                      style: AppText.body(
                        size: 13,
                        weight: FontWeight.w700,
                        color: AppColors.bg,
                      ),
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  collapseMode: CollapseMode.parallax,
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        'assets/biryani/chicken_biryani.jpg',
                        fit: BoxFit.cover,
                      ),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0x8C1C1512),
                              Color(0x8C1C1512),
                              AppColors.bg,
                            ],
                            stops: [0.0, 0.55, 1.0],
                          ),
                        ),
                      ),
                      Positioned(
                        left: 20,
                        right: 20,
                        bottom: 18,
                        child: Text(
                          mealGreeting(),
                          style: AppText.display(size: 32, height: 1.08),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ---------------- Category pills (stay pinned) ----------------
              SliverPersistentHeader(
                pinned: true,
                delegate: _PinnedHeader(
                  height: 64,
                  child: Container(
                    color: AppColors.bg,
                    alignment: Alignment.center,
                    child: CategorySelector(
                      selectedCategory: _selectedCategory,
                      onCategorySelected: (category) {
                        setState(() {
                          _selectedCategory = category;
                          _selectedFoodType =
                              null; // reset filter when category change
                        });
                        _scrollToListTop();
                      },
                    ),
                  ),
                ),
              ),

              // ---------------- Section title ----------------
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        categoryTitle,
                        style: AppText.display(
                          size: 24,
                          weight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        "${filteredItems.length} dishes",
                        style: AppText.body(size: 12, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
              ),

              // ---------------- Dishes (live cart quantities) ----------------
              StreamBuilder<QuerySnapshot>(
                stream: OrderService().getOrdersForTable(widget.tableNo),
                builder: (context, orderSnapshot) {
                  int activeOrderCount = 0;
                  if (orderSnapshot.hasData) {
                    final docs = orderSnapshot.data!.docs;

                    activeOrderCount = docs.where((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      final status = data['status'];
                      final isRedo = data['isRedo'] ?? false;

                      return status != 'paid' && isRedo == false;
                    }).length;
                  }

                  bool limitReached = activeOrderCount >= 4;

                  return StreamBuilder<QuerySnapshot>(
                    stream: CartService().getCartStream(widget.tableNo),
                    builder: (context, snapshot) {
                      // convert firestore cart to map
                      Map<String, int> quantities = {};

                      if (snapshot.hasData) {
                        for (var doc in snapshot.data!.docs) {
                          quantities[doc['id']] = (doc['quantity'] as num)
                              .toInt();
                        }
                      }

                      return SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 140),
                        sliver: SliverGrid(
                          gridDelegate:
                              const SliverGridDelegateWithMaxCrossAxisExtent(
                                maxCrossAxisExtent: 560,
                                mainAxisExtent: 112,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                              ),
                          delegate: SliverChildBuilderDelegate((
                            context,
                            index,
                          ) {
                            final item = filteredItems[index];

                            return MenuItemTile(
                              item: item,
                              quantity: quantities[item.id] ?? 0,
                              onIncrease: () {
                                if (limitReached) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        "Maximum 4 orders allowed",
                                      ),
                                    ),
                                  );
                                  return;
                                }

                                CartService().addToCart(widget.tableNo, {
                                  'id': item.id,
                                  'name': item.name,
                                  'price': item.price,
                                });
                              },
                              onDecrease: () {
                                CartService().decreaseCartItem(
                                  widget.tableNo,
                                  item.id,
                                );
                              },
                            );
                          }, childCount: filteredItems.length),
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
          _buildFloatingOrderIndicator(),
        ],
      ),

      bottomNavigationBar: _buildStatusBar(),
    );
  }

  Widget _buildStatusBar() {
    return StreamBuilder<QuerySnapshot>(
      stream: CartService().getCartStream(widget.tableNo),
      builder: (context, cartSnapshot) {
        int totalItems = 0;
        double totalPrice = 0;

        Map<String, int> quantities = {};

        if (cartSnapshot.hasData) {
          for (var doc in cartSnapshot.data!.docs) {
            final qty = (doc['quantity'] as num).toInt();
            final price = (doc['price'] as num).toDouble();

            quantities[doc['id']] = qty;
            totalItems += qty;
            totalPrice += qty * price;
          }
        }

        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (child, animation) {
            final slideAnimation = Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(animation);

            return SlideTransition(position: slideAnimation, child: child);
          },
          child: totalItems > 0
              ? Container(
                  key: const ValueKey("cartVisible"),
                  color: AppColors.bg,
                  child: viewOrderBar(quantities, totalItems, totalPrice),
                )
              : const SizedBox(key: ValueKey("cartHidden")),
        );
      },
    );
  }

  Widget _buildFloatingOrderIndicator() {
    return StreamBuilder<QuerySnapshot>(
      stream: OrderService().getOrdersForTable(widget.tableNo),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const SizedBox.shrink();
        }

        final docs = snapshot.data!.docs;

        final activeDocs = docs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          return data['status'] != 'paid';
        }).toList();

        if (activeDocs.isEmpty) return const SizedBox.shrink();

        String text;
        IconData icon;
        Color color = AppColors.accent;

        if (activeDocs.length > 1) {
          text = "${activeDocs.length} orders in progress";
          icon = Icons.list_alt_rounded;
        } else {
          final data = activeDocs.first.data() as Map<String, dynamic>;
          final status = data['status'];

          if (status == "pending") {
            text = "Order placed";
            icon = Icons.receipt_long_rounded;
          } else if (status == "preparing") {
            text = "Preparing your order";
            icon = Icons.soup_kitchen_rounded;
          } else if (status == "ready") {
            text = "Order ready";
            icon = Icons.check_circle_rounded;
            color = AppColors.veg;
          } else {
            return const SizedBox.shrink();
          }
        }

        void openProgress() {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => OrderProgressScreen(tableNo: widget.tableNo),
            ),
          );
        }

        return Positioned(
          bottom: 20,
          right: 16,
          child: GestureDetector(
            onTap: openProgress,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(999),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black54,
                    blurRadius: 16,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, color: AppColors.bg, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    text,
                    style: AppText.body(
                      size: 14,
                      weight: FontWeight.w700,
                      color: AppColors.bg,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.bg,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget viewOrderBar(
    Map<String, int> quantities,
    int totalItems,
    double totalPrice,
  ) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Container(
              padding: const EdgeInsets.fromLTRB(18, 12, 12, 12),
              decoration: BoxDecoration(
                color: AppColors.paper,
                borderRadius: BorderRadius.circular(18),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black54,
                    blurRadius: 24,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "$totalItems item${totalItems > 1 ? 's' : ''} in your table cart",
                        style: AppText.body(
                          size: 12,
                          color: AppColors.paperMuted,
                        ),
                      ),
                      Text(
                        "₹${totalPrice.toStringAsFixed(0)}",
                        style: AppText.display(
                          size: 22,
                          color: AppColors.paperInk,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: () async {
                      // Build CartItems from Firestore data
                      List<CartItem> cartItems = [];

                      quantities.forEach((id, qty) {
                        final menuItem = menuItems.firstWhere(
                          (m) => m.id == id,
                        );
                        cartItems.add(CartItem(item: menuItem, quantity: qty));
                      });

                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => OrderSummaryScreen(
                            tableNo: widget.tableNo,
                            cartItems: cartItems,
                          ),
                        ),
                      );

                      if (result == true) {
                        _lastOrderItems = cartItems;
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.bg,
                      foregroundColor: AppColors.text,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          "View order",
                          style: AppText.body(
                            size: 14,
                            weight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.arrow_forward_rounded, size: 18),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Keeps the category pills pinned under the collapsed header.
class _PinnedHeader extends SliverPersistentHeaderDelegate {
  final double height;
  final Widget child;

  _PinnedHeader({required this.height, required this.child});

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return child;
  }

  @override
  bool shouldRebuild(covariant _PinnedHeader oldDelegate) => true;
}
