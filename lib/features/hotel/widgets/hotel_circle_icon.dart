import 'package:cognexiai_safar/features/hotel/theme/hotel_app_theme.dart';
import 'package:flutter/material.dart';

class HotelCircleIcon extends StatelessWidget {
  final IconData icon;
  final double size;
  final double iconSize;
  final EdgeInsetsGeometry padding;
  final Color? iconColor;
  final Color? color;

  const HotelCircleIcon({
    super.key,
    required this.icon,
    this.size = 36,
    this.iconSize = 18,
    this.padding = const EdgeInsets.all(8),
    this.iconColor,
    this.color,
  }) : assert(
          iconColor == null || color == null,
          'Use only one of iconColor or color',
        );

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: padding,
      decoration: const BoxDecoration(
        color: AppColors.circleBg,
        shape: BoxShape.circle,
      ),
      child: Icon(
        icon,
        color: color ?? iconColor ?? AppColors.iconColor,
        size: iconSize,
      ),
    );
  }
}
