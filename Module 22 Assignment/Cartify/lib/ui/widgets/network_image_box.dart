import 'package:cartify/app/app_colors.dart';
import 'package:flutter/material.dart';

/// Safe network image container with loading placeholder and error fallback.
class NetworkImageBox extends StatelessWidget {
  const NetworkImageBox({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.borderRadius = BorderRadius.zero,
    this.fallbackIcon = Icons.shopping_bag_outlined,
    this.fallbackColor = AppColors.primary,
    this.backgroundColor = AppColors.primaryLight,
  });

  final String imageUrl;
  final BoxFit fit;
  final BorderRadius borderRadius;
  final IconData fallbackIcon;
  final Color fallbackColor;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    if (imageUrl.trim().isEmpty) {
      return _buildFallback();
    }

    return ClipRRect(
      borderRadius: borderRadius,
      child: Container(
        color: backgroundColor,
        child: Image.network(
          imageUrl,
          fit: fit,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: fallbackColor.withValues(alpha: 0.7),
                ),
              ),
            );
          },
          errorBuilder: (_, _, _) => _buildFallback(),
        ),
      ),
    );
  }

  Widget _buildFallback() {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: borderRadius,
      ),
      alignment: Alignment.center,
      child: Icon(
        fallbackIcon,
        color: fallbackColor,
        size: 28,
      ),
    );
  }
}
