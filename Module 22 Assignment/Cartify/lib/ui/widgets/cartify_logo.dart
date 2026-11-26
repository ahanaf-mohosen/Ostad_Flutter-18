import 'package:cartify/app/app_colors.dart';
import 'package:flutter/material.dart';

/// Cartify shopping bag emblem and wordmark matching the top AppBar design.
class CartifyLogo extends StatelessWidget {
  const CartifyLogo({
    super.key,
    this.iconSize = 28,
    this.fontSize = 20,
    this.centered = false,
  });

  final double iconSize;
  final double fontSize;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: iconSize + 6,
          height: iconSize + 6,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primary, AppColors.accentAmber],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            Icons.shopping_bag_rounded,
            color: Colors.white,
            size: iconSize * 0.68,
          ),
        ),
        const SizedBox(width: 8),
        RichText(
          text: TextSpan(
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
            children: const [
              TextSpan(
                text: 'Cart',
                style: TextStyle(color: AppColors.primary),
              ),
              TextSpan(
                text: 'ify',
                style: TextStyle(color: AppColors.accentAmber),
              ),
            ],
          ),
        ),
      ],
    );

    if (centered) {
      return Center(child: row);
    }
    return row;
  }
}
