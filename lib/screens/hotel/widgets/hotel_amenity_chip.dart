// ============================================================
//  hotel_amenity_chip.dart
//  Reusable widget for hotel amenities
// ============================================================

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
    if (lower.contains('gym') || lower.contains('fitness')) return Icons.fitness_center;
    if (lower.contains('restaurant') || lower.contains('dining')) return Icons.restaurant;
    if (lower.contains('bar')) return Icons.local_bar;
    if (lower.contains('parking')) return Icons.local_parking;
    if (lower.contains('room service')) return Icons.room_service;
    if (lower.contains('ac') || lower.contains('air')) return Icons.ac_unit;
    if (lower.contains('tv')) return Icons.tv;
    if (lower.contains('mini bar')) return Icons.liquor;
    if (lower.contains('safe')) return Icons.lock;
    if (lower.contains('bathtub') || lower.contains('bath')) return Icons.bathtub;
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
    final color = isSelected ? const Color(0xFF006CE4) : const Color(0xFF006CE4).withValues(alpha: 0.08);
    final textColor = isSelected ? Colors.white : const Color(0xFF006CE4);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFF006CE4) : const Color(0xFF006CE4).withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_getAmenityIcon(amenity), size: 14, color: textColor),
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
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF006CE4).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(_getIcon(amenity), color: const Color(0xFF006CE4), size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              amenity,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ),
          Icon(Icons.check, color: Colors.green.shade600, size: 16),
        ],
      ),
    );
  }
}
