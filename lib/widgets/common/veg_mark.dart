import 'package:flutter/material.dart';
import 'package:kitchen_order_mgmt_app/core/theme/app_theme.dart';
import 'package:kitchen_order_mgmt_app/enums/food_type.dart';

/// Indian-standard veg (green dot) / non-veg (red triangle) mark.
class VegMark extends StatelessWidget {
  final FoodType type;
  final double size;

  const VegMark({super.key, required this.type, this.size = 14});

  @override
  Widget build(BuildContext context) {
    final isVeg = type == FoodType.veg;
    final color = isVeg ? AppColors.veg : AppColors.nonVeg;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        border: Border.all(color: color, width: 1.5),
        borderRadius: BorderRadius.circular(3),
      ),
      alignment: Alignment.center,
      child: isVeg
          ? Container(
              width: size * 0.45,
              height: size * 0.45,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            )
          : CustomPaint(
              size: Size(size * 0.55, size * 0.45),
              painter: _TrianglePainter(color),
            ),
    );
  }
}

class _TrianglePainter extends CustomPainter {
  final Color color;
  _TrianglePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _TrianglePainter oldDelegate) =>
      oldDelegate.color != color;
}
