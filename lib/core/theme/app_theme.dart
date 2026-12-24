import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// "Midnight Kitchen" colour palette used across the customer and kitchen screens.
class AppColors {
  AppColors._();

  static const Color bg = Color(0xFF1C1512); // customer background
  static const Color kitchenBg = Color(0xFF14100E); // kitchen background
  static const Color surface = Color(0xFF2A201B); // cards (customer)
  static const Color surfaceAlt = Color(0xFF221A16); // cards (kitchen)
  static const Color line = Color(0xFF3A2E27);
  static const Color lineSoft = Color(0xFF4A3B32);

  static const Color text = Color(0xFFF5EDE6);
  static const Color textSoft = Color(0xFFE4D6CB);
  static const Color muted = Color(0xFFB8A79A);

  static const Color accent = Color(0xFFF26B3A); // orange
  static const Color accentSoft = Color(0xFFF9B38F);
  static const Color accentDeep = Color(0xFF4A2416);

  static const Color veg = Color(0xFF3FA34D);
  static const Color vegSoft = Color(0xFF9DD3A5);
  static const Color vegDeep = Color(0xFF1F3A24);
  static const Color nonVeg = Color(0xFFD9483B);

  static const Color amber = Color(0xFFE9A23B);
  static const Color amberSoft = Color(0xFFF5D08A);

  static const Color paper = Color(0xFFF5EDE6); // receipt paper
  static const Color paperInk = Color(0xFF1C1512);
  static const Color paperMuted = Color(0xFF6B5A50);
}

/// Text styles: Fraunces (serif headings), DM Sans (body), DM Mono (receipts, timers).
class AppText {
  AppText._();

  static TextStyle display({
    double size = 24,
    FontWeight weight = FontWeight.w700,
    Color color = AppColors.text,
    double? height,
  }) {
    return GoogleFonts.fraunces(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
    );
  }

  static TextStyle body({
    double size = 14,
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.text,
    double? letterSpacing,
    double? height,
  }) {
    return GoogleFonts.dmSans(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
    );
  }

  static TextStyle mono({
    double size = 14,
    FontWeight weight = FontWeight.w500,
    Color color = AppColors.paperInk,
  }) {
    return GoogleFonts.dmMono(fontSize: size, fontWeight: weight, color: color);
  }
}

/// App-wide dark theme so dialogs, snack bars and inputs match the screens.
class AppTheme {
  AppTheme._();

  static ThemeData get dark {
    final base = ThemeData(brightness: Brightness.dark, useMaterial3: true);

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.bg,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.accent,
        onPrimary: AppColors.bg,
        secondary: AppColors.accentSoft,
        surface: AppColors.surface,
        onSurface: AppColors.text,
        error: AppColors.nonVeg,
      ),
      textTheme: GoogleFonts.dmSansTextTheme(base.textTheme).apply(
        bodyColor: AppColors.text,
        displayColor: AppColors.text,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titleTextStyle: AppText.display(size: 22),
        contentTextStyle: AppText.body(size: 15, color: AppColors.textSoft),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.paper,
        contentTextStyle: AppText.body(
          size: 14,
          weight: FontWeight.w700,
          color: AppColors.paperInk,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.accent,
      ),
      dividerTheme: const DividerThemeData(color: AppColors.line),
    );
  }
}

/// Greeting on the menu hero, based on the customer's phone time.
String mealGreeting([DateTime? now]) {
  final hour = (now ?? DateTime.now()).hour;
  if (hour >= 5 && hour < 12) return "What are we having\nthis morning?";
  if (hour >= 12 && hour < 17) return "What are we having\nfor lunch?";
  if (hour >= 17 && hour < 21) return "What are we eating\nthis evening?";
  return "What are we eating\ntonight?";
}

/// Short "x min" label for how long ago an order was placed.
String minutesAgo(DateTime? time) {
  if (time == null) return "--";
  final mins = DateTime.now().difference(time).inMinutes;
  if (mins < 1) return "just now";
  if (mins < 60) return "$mins min";
  final hours = mins ~/ 60;
  return "${hours}h ${mins % 60}m";
}
