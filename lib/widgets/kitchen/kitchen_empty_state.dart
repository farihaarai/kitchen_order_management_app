import 'package:flutter/material.dart';
import 'package:kitchen_order_mgmt_app/core/theme/app_theme.dart';

/// Friendly empty message used by the kitchen tabs.
class KitchenEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const KitchenEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Icon(icon, color: AppColors.accentSoft, size: 34),
            ),
            const SizedBox(height: 16),
            Text(title, style: AppText.display(size: 22)),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: AppText.body(size: 14, color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}
