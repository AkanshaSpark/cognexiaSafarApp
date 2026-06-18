// ============================================================
//  hotel_amenity_chip.dart
//  Reusable widget for hotel amenities
// ============================================================

import 'package:cognexiai_safar/features/hotel/theme/hotel_app_theme.dart';
import 'package:cognexiai_safar/features/hotel/widgets/hotel_circle_icon.dart';
import 'package:flutter/material.dart';

class HotelAmenityChip extends StatelessWidget {
  final String amenity;
  final bool isSelected;
  final VoidCallback? onTap;

  const HotelAmenityChip({
    super.key,
    required this.amenity,
    this.isSelected = false,
    this.onTap,
  });

  IconData _getAmenityIcon(String amenity) {
    final lower = amenity.toLowerCase();
    if (lower.contains('wifi')) return Icons.wifi;
    if (lower.contains('pool')) return Icons.pool;
    if (lower.contains('spa')) return Icons.spa;
    if (lower.contains('gym') || lower.contains('fitness')) {
      return Icons.fitness_center;
    }
    if (lower.contains('restaurant') || lower.contains('dining')) {
      return Icons.restaurant;
    }
    if (lower.contains('bar')) return Icons.local_bar;
    if (lower.contains('parking')) return Icons.local_parking;
    if (lower.contains('room service')) return Icons.room_service;
    if (lower.contains('ac') || lower.contains('air')) return Icons.ac_unit;
    if (lower.contains('tv')) return Icons.tv;
    if (lower.contains('mini bar')) return Icons.liquor;
    if (lower.contains('safe')) return Icons.lock;
    if (lower.contains('bathtub') || lower.contains('bath')) {
      return Icons.bathtub;
    }
    if (lower.contains('butler')) return Icons.person;
    if (lower.contains('business')) return Icons.business_center;
    if (lower.contains('concierge')) return Icons.support_agent;
    if (lower.contains('valet')) return Icons.directions_car;
    if (lower.contains('laundry')) return Icons.local_laundry_service;
    if (lower.contains('airport')) return Icons.flight;
    if (lower.contains('pet')) return Icons.pets;
    return Icons.check_circle_outline;
  }

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? AppColors.iconColor : AppColors.circleBg;
    final textColor = isSelected ? AppColors.textLight : AppColors.iconColor;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.iconColor : AppColors.circleBg,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            HotelCircleIcon(
              icon: _getAmenityIcon(amenity),
              size: 24,
              iconSize: 13,
              padding: const EdgeInsets.all(5),
            ),
            const SizedBox(width: 6),
            Text(
              amenity,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Large amenity tile for detail screen
class HotelAmenityTile extends StatelessWidget {
  final String amenity;

  const HotelAmenityTile({super.key, required this.amenity});

  IconData _getIcon(String amenity) {
    final lower = amenity.toLowerCase();
    if (lower.contains('wifi')) return Icons.wifi;
    if (lower.contains('pool')) return Icons.pool;
    if (lower.contains('spa')) return Icons.spa;
    if (lower.contains('gym')) return Icons.fitness_center;
    if (lower.contains('restaurant')) return Icons.restaurant;
    if (lower.contains('bar')) return Icons.local_bar;
    if (lower.contains('parking')) return Icons.local_parking;
    if (lower.contains('room service')) return Icons.room_service;
    if (lower.contains('business')) return Icons.business_center;
    if (lower.contains('concierge')) return Icons.support_agent;
    return Icons.check_circle_outline;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          HotelCircleIcon(icon: _getIcon(amenity)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              amenity,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ),
          const HotelCircleIcon(
            icon: Icons.check,
            size: 24,
            iconSize: 12,
            padding: EdgeInsets.all(5),
          ),
        ],
      ),
    );
  }
}
