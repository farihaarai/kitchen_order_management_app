import 'package:flutter/material.dart';
import 'package:kitchen_order_mgmt_app/core/theme/app_theme.dart';
import 'package:kitchen_order_mgmt_app/screens/customer/customer_screen.dart';

class WelcomeScreen extends StatelessWidget {
  final int tableNo;
  const WelcomeScreen({super.key, required this.tableNo});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Full-screen food photo
          Image.asset('assets/biryani/chicken_biryani.jpg', fit: BoxFit.cover),

          // Dark fade so the text stays readable
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x591C1512), Color(0xB31C1512), AppColors.bg],
                stops: [0.0, 0.5, 0.9],
              ),
            ),
          ),

          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(28, 24, 28, 36),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top row: brand + table badge
                      Row(
                        children: [
                          Text(
                            "ROYAL SPICE",
                            style: AppText.body(
                              size: 12,
                              weight: FontWeight.w700,
                              color: AppColors.accentSoft,
                              letterSpacing: 3,
                            ),
                          ),
                          const Spacer(),
                          _TableBadge(tableNo: tableNo),
                        ],
                      ),

                      const Spacer(),

                      Text(
                        "Welcome to",
                        style: AppText.body(
                          size: 16,
                          color: AppColors.textSoft,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "Royal Spice",
                        style: AppText.display(size: 48, height: 1.0),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        "Browse the menu, order from your table and follow your food live, right up to the bill.",
                        style: AppText.body(
                          size: 15,
                          color: AppColors.textSoft,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 32),

                      SizedBox(
                        width: double.infinity,
                        height: 58,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    CustomerScreen(tableNo: tableNo),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.accent,
                            foregroundColor: AppColors.bg,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "View menu",
                                style: AppText.body(
                                  size: 17,
                                  weight: FontWeight.w700,
                                  color: AppColors.bg,
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Icon(Icons.arrow_forward_rounded),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Center(
                        child: Text(
                          "Powered by DineFlow",
                          style: AppText.body(size: 12, color: AppColors.muted),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TableBadge extends StatelessWidget {
  final int tableNo;
  const _TableBadge({required this.tableNo});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.accent,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        "Table $tableNo",
        style: AppText.body(
          size: 13,
          weight: FontWeight.w700,
          color: AppColors.bg,
        ),
      ),
    );
  }
}
