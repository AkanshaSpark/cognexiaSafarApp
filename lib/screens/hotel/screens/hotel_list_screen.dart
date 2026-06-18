// ============================================================
//  hotel_list_screen.dart
//  Hotel results list with filters, sorting, map view toggle
// ============================================================

import 'package:flutter/material.dart';
import '../models/hotel_model.dart';
import '../widgets/hotel_card_widget.dart';
import '../widgets/hotel_filter_widget.dart';
import 'hotel_detail_screen.dart';

class HotelListScreen extends StatefulWidget {
  final HotelSearchQuery query;

  const HotelListScreen({super.key, required this.query});

  @override
  State<HotelListScreen> createState() => _HotelListScreenState();
}

class _HotelListScreenState extends State<HotelListScreen> {
  late HotelSearchQuery _query;
  late List<HotelModel> _hotels;
  late List<HotelModel> _filteredHotels;
  bool _isLoading = true;
  final Set<String> _wishlist = {};

  @override
  void initState() {
    super.initState();
    _query = widget.query;
    _loadHotels();
  }

  Future<void> _loadHotels() async {
    // Simulate API call
    await Future.delayed(const Duration(milliseconds: 800));
    setState(() {
      _hotels = HotelDummyData.getHotels();
      print("HOTELS LENGTH: ${_hotels.length}");
      _filteredHotels = _applyFilters(_hotels);
      _isLoading = false;
    });
  }

  List<HotelModel> _applyFilters(List<HotelModel> hotels) {
    var filtered =
        hotels.where((h) {
          if (_query.minPrice != null && h.pricePerNight < _query.minPrice!) {
            return false;
          }
          if (_query.maxPrice != null && h.pricePerNight > _query.maxPrice!) {
            return false;
          }
          if (_query.minStarRating != null &&
              h.starRating < _query.minStarRating!) {
            return false;
          }
          if (_query.amenities != null && _query.amenities!.isNotEmpty) {
            for (final amenity in _query.amenities!) {
              if (!h.amenities.contains(amenity)) return false;
            }
          }
          return true;
        }).toList();

    switch (_query.sortBy) {
      case 'price_low':
        filtered.sort((a, b) => a.pricePerNight.compareTo(b.pricePerNight));
        break;
      case 'price_high':
        filtered.sort((a, b) => b.pricePerNight.compareTo(a.pricePerNight));
        break;
      case 'rating':
        filtered.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case 'distance':
        filtered.sort(
          (a, b) => a.distanceFromCenter.compareTo(b.distanceFromCenter),
        );
        break;
      default:
        filtered.sort((a, b) => b.reviewCount.compareTo(a.reviewCount));
    }
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF006CE4),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _query.city,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            Text(
              '${_formatDate(_query.checkIn)} → ${_formatDate(_query.checkOut)} · ${_query.adults} Guest${_query.adults > 1 ? 's' : ''}',
              style: TextStyle(
                fontSize: 11,
                color: Colors.white.withValues(alpha: 0.85),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune),
            onPressed:
                () => HotelFilterSheet.show(
                  context,
                  query: _query,
                  onApply: (newQuery) {
                    setState(() {
                      _query = newQuery;
                      _filteredHotels = _applyFilters(_hotels);
                    });
                  },
                ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Sort chips
          _SortBar(
            currentSort: _query.sortBy,
            onSortChanged: (sort) {
              setState(() {
                _query.sortBy = sort;
                _filteredHotels = _applyFilters(_hotels);
              });
            },
          ),

          // Results count
          if (!_isLoading)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              color: Colors.white,
              child: Row(
                children: [
                  Text(
                    '${_filteredHotels.length} properties found',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${_query.nights} night${_query.nights > 1 ? 's' : ''}',
                      style: TextStyle(
                        color: Colors.green.shade700,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Hotel List
          Expanded(
            child:
                _isLoading
                    ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF006CE4),
                      ),
                    )
                    : _filteredHotels.isEmpty
                    ? _EmptyState()
                    : RefreshIndicator(
                      color: const Color(0xFF006CE4),
                      onRefresh: _loadHotels,
                      child: ListView.builder(
                        padding: const EdgeInsets.only(top: 8, bottom: 20),
                        itemCount: _filteredHotels.length,
                        itemBuilder: (_, i) {
                          final hotel = _filteredHotels[i];
                          return HotelCard(
                            hotel: hotel,
                            nights: _query.nights,
                            isWishlisted: _wishlist.contains(hotel.id),
                            onWishlistTap: () {
                              setState(() {
                                if (_wishlist.contains(hotel.id)) {
                                  _wishlist.remove(hotel.id);
                                } else {
                                  _wishlist.add(hotel.id);
                                }
                              });
                            },
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (_) => HotelDetailScreen(
                                        hotel: hotel,
                                        query: _query,
                                      ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day} ${months[date.month]}';
  }
}

class _SortBar extends StatelessWidget {
  final String currentSort;
  final Function(String) onSortChanged;

  const _SortBar({required this.currentSort, required this.onSortChanged});

  @override
  Widget build(BuildContext context) {
    final options = {
      'popularity': 'Popular',
      'price_low': 'Cheapest',
      'rating': 'Top Rated',
      'distance': 'Nearest',
    };

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children:
              options.entries.map((entry) {
                final selected = currentSort == entry.key;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => onSortChanged(entry.key),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color:
                            selected ? const Color(0xFF006CE4) : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color:
                              selected
                                  ? const Color(0xFF006CE4)
                                  : Colors.grey.shade300,
                        ),
                      ),
                      child: Text(
                        entry.value,
                        style: TextStyle(
                          color: selected ? Colors.white : Colors.grey.shade700,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.hotel_outlined, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            'No hotels found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try adjusting your filters',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade400),
          ),
        ],
      ),
    );
  }
}
