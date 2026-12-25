import 'package:flutter/material.dart';
import 'package:kitchen_order_mgmt_app/core/theme/app_theme.dart';

/// Shared helpers for the admin charts (axis steps, labels, colours).
class ChartHelpers {
  ChartHelpers._();

  /// Grid line colour on the dark cards.
  static const Color grid = Color(0xFF2E241F);

  /// Colour of the bars that are not highlighted.
  static const Color dimBar = Color(0xFF5A4335);

  /// A "nice" step for the Y axis so we get about 5 grid lines.
  static double niceInterval(double maxValue) {
    double interval = maxValue / 5;

    if (interval <= 10) {
      interval = interval.ceilToDouble();
    } else if (interval <= 100) {
      interval = (interval / 10).ceil() * 10;
    } else if (interval <= 1000) {
      interval = (interval / 100).ceil() * 100;
    } else if (interval <= 5000) {
      interval = (interval / 500).ceil() * 500;
    } else {
      interval = (interval / 1000).ceil() * 1000;
    }

    return interval <= 0 ? 1 : interval;
  }

  /// 0 -> "12 AM", 13 -> "1 PM"
  static String hourLabel(num value) {
    final hour = value.toInt();
    final period = hour >= 12 ? "PM" : "AM";
    int h = hour % 12;
    if (h == 0) h = 12;
    return "$h $period";
  }

  /// 1250 -> "₹1.3k", 800 -> "₹800"
  static String money(num value) {
    if (value >= 1000) return "₹${(value / 1000).toStringAsFixed(1)}k";
    return "₹${value.toInt()}";
  }

  /// Small grey label used on both axes.
  static Widget axisText(String text) {
    return Text(text, style: AppText.body(size: 11, color: AppColors.muted));
  }

  /// Shown inside a chart card when there is nothing to draw yet.
  static Widget empty(String text) {
    return Center(
      child: Text(text, style: AppText.body(size: 14, color: AppColors.muted)),
    );
  }
}
