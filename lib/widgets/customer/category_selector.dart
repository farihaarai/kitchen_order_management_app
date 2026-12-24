import 'package:flutter/material.dart';
import 'package:kitchen_order_mgmt_app/core/data/category_data.dart';
import 'package:kitchen_order_mgmt_app/core/theme/app_theme.dart';
import 'package:kitchen_order_mgmt_app/enums/menu_category.dart';

/// Horizontal row of category pills (Starters, Curries, ...).
class CategorySelector extends StatelessWidget {
  final MenuCategory selectedCategory;
  final Function(MenuCategory) onCategorySelected;

  const CategorySelector({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: categoryItems.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = categoryItems[index];
          final isSelected = category.category == selectedCategory;

          return GestureDetector(
            onTap: () => onCategorySelected(category.category),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.only(left: 4, right: 16),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.accent : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: isSelected ? AppColors.accent : AppColors.lineSoft,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 17,
                    backgroundImage: AssetImage(category.image),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    category.title,
                    style: AppText.body(
                      size: 14,
                      weight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? AppColors.bg : AppColors.textSoft,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
