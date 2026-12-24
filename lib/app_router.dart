import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kitchen_order_mgmt_app/screens/admin/admin_dashboard_screen.dart';
import 'package:kitchen_order_mgmt_app/screens/customer/welcome_screen.dart';
import 'package:kitchen_order_mgmt_app/screens/kitchen/kitchen_login_screen.dart';

final GoRouter appRouter = GoRouter(
  routes: <GoRoute>[
    GoRoute(
      path: '/kitchen',
      builder: (context, state) {
        return const KitchenLoginScreen();
      },
    ),

    GoRoute(
      path: '/table/:tableNo',
      builder: (context, state) {
        // Extract parameter from URL
        final tableNoString = state.pathParameters['tableNo'];

        // Convert to int safely
        final tableNo = int.tryParse(tableNoString ?? '');

        // If invalid, go to start screen
        // if (tableNo == null) {
        //   return const StartScreen();
        // }

        return WelcomeScreen(tableNo: tableNo!);
      },
    ),

    GoRoute(
      path: '/admin',
      builder: (context, state) {
        // Admin keeps the default light look for now (redesign planned later)
        return Theme(
          data: ThemeData(useMaterial3: true),
          child: const AdminDashboardScreen(),
        );
      },
    ),
  ],
);
