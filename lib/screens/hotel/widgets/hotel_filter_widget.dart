// ============================================================
//  hotel_filter_widget.dart
//  Filter bottom sheet for hotel search
// ============================================================

import 'package:flutter/material.dart';
import '../models/hotel_model.dart';

class HotelFilterSheet extends StatefulWidget {
  final HotelSearchQuery query;
  final Function(HotelSearchQuery) onApply;

  const HotelFilterSheet({
    super.key,
    required this.query,
    required this.onApply,
  });

  static void show(
    BuildContext context, {
    required HotelSearchQuery query,
    required Function(HotelSearchQuery) onApply,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => HotelFilterSheet(query: query, onApply: onApply),
    );
  }

  @override
  State<HotelFilterSheet> createState() => _HotelFilterSheetState();
}

class _HotelFilterSheetState extends State<HotelFilterSheet> {
  late RangeValues _priceRange;
  late int _starRating;
  late String _sortBy;
  late List<String> _selectedAmenities;

  final List<String> _allAmenities = [
    'Free WiFi', 'Swimming Pool', 'Spa', 'Gym', 'Restaurant',
    'Bar', 'Room Service', 'Parking', 'Business Center', 'Pets Allowed'
  ];

  final List<String> _sortOptions = [
    'popularity', 'price_low', 'price_high', 'rating', 'distance'
  ];

  final Map<String, String> _sortLabels = {
    'popularity': 'Most Popular',
    'price_low': 'Price: Low to High',
    'price_high': 'Price: High to Low',
    'rating': 'Guest Rating',
    'distance': 'Distance from Center',
  };

  @override
  void initState() {
    super.initState();
    _priceRange = RangeValues(
      widget.query.minPrice ?? 500,
      widget.query.maxPrice ?? 50000,
    );
    _starRating = widget.query.minStarRating ?? 0;
    _sortBy = widget.query.sortBy;
    _selectedAmenities = List.from(widget.query.amenities ?? []);
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (_, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Filters',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                    ),
                    TextButton(
                      onPressed: _resetFilters,
                      child: const Text('Reset All', style: TextStyle(color: Color(0xFF006CE4))),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(20),
                  children: [
                    // Sort By
                    _SectionTitle(title: 'Sort By'),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _sortOptions.map((opt) {
                        final selected = _sortBy == opt;
                        return GestureDetector(
                          onTap: () => setState(() => _sortBy = opt),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(
                              color: selected ? const Color(0xFF006CE4) : Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: selected ? const Color(0xFF006CE4) : Colors.grey.shade300,
                              ),
                            ),
                            child: Text(
                              _sortLabels[opt]!,
                              style: TextStyle(
                                color: selected ? Colors.white : Colors.grey.shade700,
                                fontWeight: FontWeight.w500,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 24),
                    // Price Range
                    _SectionTitle(title: 'Price per Night'),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '₹${_priceRange.start.toInt()}',
                          style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF006CE4)),
                        ),
                        Text(
                          '₹${_priceRange.end.toInt()}',
                          style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF006CE4)),
                        ),
                      ],
                    ),
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: const Color(0xFF006CE4),
                        inactiveTrackColor: Colors.grey.shade200,
                        thumbColor: const Color(0xFF006CE4),
                        overlayColor: const Color(0xFF006CE4).withValues(alpha: 0.1),
                      ),
                      child: RangeSlider(
                        values: _priceRange,
                        min: 500,
                        max: 100000,
                        divisions: 200,
                        onChanged: (val) => setState(() => _priceRange = val),
                      ),
                    ),

                    const SizedBox(height: 24),
                    // Star Rating
                    _SectionTitle(title: 'Star Rating'),
                    const SizedBox(height: 12),
                    Row(
                      children: [0, 3, 4, 5].map((star) {
                        final selected = _starRating == star;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: GestureDetector(
                            onTap: () => setState(() => _starRating = star),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                color: selected ? const Color(0xFF006CE4) : Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: selected ? const Color(0xFF006CE4) : Colors.grey.shade300,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (star == 0)
                                    Text(
                                      'Any',
                                      style: TextStyle(
                                        color: selected ? Colors.white : Colors.grey.shade700,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    )
                                  else ...[
                                    Icon(Icons.star, color: selected ? Colors.white : Colors.amber, size: 14),
                                    const SizedBox(width: 4),
                                    Text(
                                      '$star+',
                                      style: TextStyle(
                                        color: selected ? Colors.white : Colors.grey.shade700,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 24),
                    // Amenities
                    _SectionTitle(title: 'Amenities'),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _allAmenities.map((amenity) {
                        final selected = _selectedAmenities.contains(amenity);
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              if (selected) {
                                _selectedAmenities.remove(amenity);
                              } else {
                                _selectedAmenities.add(amenity);
                              }
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                            decoration: BoxDecoration(
                              color: selected ? const Color(0xFF006CE4).withValues(alpha: 0.1) : Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: selected ? const Color(0xFF006CE4) : Colors.grey.shade300,
                              ),
                            ),
                            child: Text(
                              amenity,
                              style: TextStyle(
                                color: selected ? const Color(0xFF006CE4) : Colors.grey.shade700,
                                fontWeight: FontWeight.w500,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
              // Apply button
              Padding(
                padding: EdgeInsets.only(
                  left: 20, right: 20, bottom: MediaQuery.of(context).padding.bottom + 20, top: 12,
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _applyFilters,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF006CE4),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Apply Filters',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _resetFilters() {
    setState(() {
      _priceRange = const RangeValues(500, 50000);
      _starRating = 0;
      _sortBy = 'popularity';
      _selectedAmenities = [];
    });
  }

  void _applyFilters() {
    final updatedQuery = HotelSearchQuery(
      city: widget.query.city,
      checkIn: widget.query.checkIn,
      checkOut: widget.query.checkOut,
      adults: widget.query.adults,
      children: widget.query.children,
      rooms: widget.query.rooms,
      minPrice: _priceRange.start,
      maxPrice: _priceRange.end,
      minStarRating: _starRating == 0 ? null : _starRating,
      amenities: _selectedAmenities.isEmpty ? null : _selectedAmenities,
      sortBy: _sortBy,
    );
    widget.onApply(updatedQuery);
    Navigator.pop(context);
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF1A1A2E)),
    );
  }
}
