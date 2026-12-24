import 'package:flutter/material.dart';
import 'package:kitchen_order_mgmt_app/core/theme/app_theme.dart';
import 'package:kitchen_order_mgmt_app/screens/kitchen/kitchen_screen.dart';

class KitchenLoginScreen extends StatefulWidget {
  const KitchenLoginScreen({super.key});

  @override
  State<KitchenLoginScreen> createState() => _KitchenLoginScreenState();
}

class _KitchenLoginScreenState extends State<KitchenLoginScreen> {
  final pinController = TextEditingController();

  final String kitchenPin = "****";

  void checkPin() {
    if (pinController.text == kitchenPin) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const KitchenScreen()),
      );
    } else {
      pinController.clear();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Invalid Kitchen PIN")));
    }
  }

  @override
  void dispose() {
    pinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.kitchenBg,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Brand mark
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(
                    Icons.restaurant_menu_rounded,
                    color: AppColors.kitchenBg,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 18),
                Text("Kitchen", style: AppText.display(size: 34)),
                const SizedBox(height: 4),
                Text(
                  "ROYAL SPICE · DINEFLOW",
                  style: AppText.body(
                    size: 12,
                    weight: FontWeight.w700,
                    color: AppColors.muted,
                    letterSpacing: 3,
                  ),
                ),
                const SizedBox(height: 32),

                // Login card
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.lock_outline_rounded,
                            color: AppColors.accentSoft,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            "Enter kitchen PIN",
                            style: AppText.body(
                              size: 15,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      TextField(
                        controller: pinController,
                        keyboardType: TextInputType.number,
                        obscureText: true,
                        obscuringCharacter: "●",
                        textAlign: TextAlign.center,
                        autofocus: true,
                        onSubmitted: (_) => checkPin(),
                        style: AppText.mono(
                          size: 28,
                          color: AppColors.text,
                        ),
                        cursorColor: AppColors.accent,
                        decoration: InputDecoration(
                          hintText: "• • • •",
                          hintStyle: AppText.mono(
                            size: 24,
                            color: AppColors.lineSoft,
                          ),
                          filled: true,
                          fillColor: AppColors.kitchenBg,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 18,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: AppColors.line,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: AppColors.accent,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton(
                          onPressed: checkPin,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.accent,
                            foregroundColor: AppColors.kitchenBg,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            "Open kitchen",
                            style: AppText.body(
                              size: 16,
                              weight: FontWeight.w700,
                              color: AppColors.kitchenBg,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
