import 'package:flutter/material.dart';
import 'package:kitchen_order_mgmt_app/core/theme/app_theme.dart';
import 'package:kitchen_order_mgmt_app/enums/food_type.dart';
import 'package:kitchen_order_mgmt_app/models/menu_item.dart';
import 'package:kitchen_order_mgmt_app/widgets/common/veg_mark.dart';

/// One dish row on the menu: photo, veg mark, name, price and ADD / − n + control.
class MenuItemTile extends StatelessWidget {
  final MenuItem item;
  final int quantity;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;

  const MenuItemTile({
    super.key,
    required this.item,
    required this.quantity,
    required this.onIncrease,
    required this.onDecrease,
  });

  @override
  Widget build(BuildContext context) {
    final isVeg = item.type == FoodType.veg;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: quantity > 0 ? AppColors.accent : Colors.transparent,
          width: 1.2,
        ),
      ),
      child: Row(
        children: [
          // Dish photo
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.asset(
              item.image,
              width: 88,
              height: 88,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 14),

          // Name, type and price
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    VegMark(type: item.type, size: 13),
                    const SizedBox(width: 6),
                    Text(
                      isVeg ? "Veg" : "Non-veg",
                      style: AppText.body(size: 11, color: AppColors.muted),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  item.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body(size: 16, weight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  "₹${item.price.toStringAsFixed(0)}",
                  style: AppText.display(
                    size: 17,
                    weight: FontWeight.w500,
                    color: AppColors.accentSoft,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // ADD button or quantity stepper
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: quantity == 0
                ? OutlinedButton(
                    key: const ValueKey("add"),
                    onPressed: onIncrease,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.accent,
                      side: const BorderSide(
                        color: AppColors.accent,
                        width: 1.5,
                      ),
                      minimumSize: const Size(72, 42),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      "ADD",
                      style: AppText.body(
                        size: 14,
                        weight: FontWeight.w700,
                        color: AppColors.accent,
                      ),
                    ),
                  )
                : Container(
                    key: const ValueKey("stepper"),
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _StepButton(icon: Icons.remove, onTap: onDecrease),
                        Text(
                          quantity.toString(),
                          style: AppText.body(
                            size: 15,
                            weight: FontWeight.w700,
                            color: AppColors.bg,
                          ),
                        ),
                        _StepButton(icon: Icons.add, onTap: onIncrease),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _StepButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 34,
        height: 42,
        child: Icon(icon, size: 18, color: AppColors.bg),
      ),
    );
  }
}
