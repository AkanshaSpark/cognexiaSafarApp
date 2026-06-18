// ============================================================
//  hotel_list_screen.dart
//  MakeMyTrip-style hotel results list
// ============================================================

import 'package:cognexiai_safar/features/hotel/models/hotel_model.dart';
import 'package:cognexiai_safar/features/hotel/screens/hotel_detail_screen.dart';
import 'package:cognexiai_safar/features/hotel/theme/hotel_app_theme.dart';
import 'package:cognexiai_safar/features/hotel/widgets/hotel_card_widget.dart';
import 'package:cognexiai_safar/features/hotel/widgets/hotel_circle_icon.dart';
import 'package:cognexiai_safar/features/hotel/widgets/hotel_filter_widget.dart';
import 'package:flutter/material.dart';

class HotelListScreen extends StatefulWidget {
  final HotelSearchQuery? query;
  final String? cityName;
  final Map<String, dynamic>? preSelectedHotel; // ← sirf yeh line add karo

  const HotelListScreen({
    super.key,
    this.query,
    this.cityName,
    this.preSelectedHotel, // ← sirf yeh line add karo
  }) : assert(
          query != null || cityName != null,
          'Provide either query or cityName',
        );

  @override
  State<HotelListScreen> createState() => _HotelListScreenState();
}

class _HotelListScreenState extends State<HotelListScreen> {
  static const double _searchHeaderExpandedHeight = 134;

  late final HotelSearchQuery _query;
  List<HotelModel> _allHotels = [];
  List<HotelModel> _displayedHotels = [];
  bool _isLoading = true;
  String _selectedSort = 'Rating';
  double _selectedMaxPrice = 0;
  double _selectedMinRating = 0;

  @override
  void initState() {
    super.initState();
    _query = widget.query ?? _queryFromCity(widget.cityName!);
    _loadHotels();

    // Agar Top Rated card se aaya hai
    if (widget.preSelectedHotel != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '📍 ${widget.preSelectedHotel!["name"]}',
            ),
            backgroundColor: AppColors.iconColor,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );
      });
    }
  }

  HotelSearchQuery _queryFromCity(String cityName) {
    final checkIn = DateTime.now().add(const Duration(days: 1));
    return HotelSearchQuery(
      city: cityName,
      checkIn: checkIn,
      checkOut: checkIn.add(const Duration(days: 1)),
      adults: 2,
      rooms: 1,
    );
  }

  Future<void> _loadHotels() async {
    await Future.delayed(const Duration(milliseconds: 550));
    if (!mounted) return;
    final hotels = HotelCityData.topHotelsForCity(_query.city);
    final maxPrice = _highestPrice(hotels);
    setState(() {
      _allHotels = hotels;
      _selectedMaxPrice = maxPrice;
      _displayedHotels = _sortedHotels(hotels);
      _isLoading = false;
    });
  }

  double _highestPrice(List<HotelModel> hotels) {
    if (hotels.isEmpty) return 0;
    return hotels
        .map((hotel) => hotel.pricePerNight)
        .reduce((value, price) => value > price ? value : price);
  }

  List<HotelModel> _sortedHotels(List<HotelModel> hotels) {
    final sorted = List<HotelModel>.from(hotels);
    switch (_selectedSort) {
      case 'Price':
        sorted.sort((a, b) => a.pricePerNight.compareTo(b.pricePerNight));
        break;
      case 'Rating':
        sorted.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      default:
        sorted.sort((a, b) => b.reviewCount.compareTo(a.reviewCount));
    }
    return sorted;
  }

  void _changeSort(String sort) {
    setState(() {
      _selectedSort = sort;
      _displayedHotels = _sortedHotels(_displayedHotels);
    });
  }

  void _applyFilters({required double maxPrice, required double minRating}) {
    setState(() {
      _selectedMaxPrice = maxPrice;
      _selectedMinRating = minRating;
      final filtered = _allHotels.where((hotel) {
        return hotel.pricePerNight <= maxPrice && hotel.rating >= minRating;
      }).toList();
      _displayedHotels = _sortedHotels(filtered);
    });
  }

  void _openFilterSheet() {
    if (_allHotels.isEmpty) return;
    HotelFilterWidget.show(
      context,
      maxPrice: _highestPrice(_allHotels),
      selectedPrice: _selectedMaxPrice,
      selectedRating: _selectedMinRating,
      onApply: (price, rating) {
        _applyFilters(maxPrice: price, minRating: rating);
      },
    );
  }

  void _openHotelDetails(HotelModel hotel) {
    Navigator.of(context).push(
      _hotelFlowRoute(
        HotelDetailScreen(
          hotel: hotel,
          query: _query,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        title: Text(
          'Top Hotels in ${_query.city}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        top: false,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: _searchHeaderExpandedHeight,
              floating: true,
              snap: true,
              pinned: false,
              toolbarHeight: 0,
              collapsedHeight: 0,
              backgroundColor: AppColors.background,
              elevation: 0,
              flexibleSpace: FlexibleSpaceBar(
                background: SearchSection(query: _query),
              ),
            ),
            SliverToBoxAdapter(
              child: FilterRow(
                selectedSort: _selectedSort,
                resultCount: _isLoading ? null : _displayedHotels.length,
                onSortSelected: _changeSort,
                onFilterTap: _openFilterSheet,
              ),
            ),
            if (_isLoading)
              const _HotelLoadingSliver()
            else if (_displayedHotels.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: _EmptyHotelsMessage(),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((_, i) {
                    if (i.isOdd) return const SizedBox(height: 12);
                    final hotel = _displayedHotels[i ~/ 2];
                    return HotelCardWidget(
                      image: hotel.images.first,
                      name: hotel.name,
                      location: hotel.location,
                      rating: hotel.rating,
                      price: hotel.pricePerNight,
                      onTap: () => _openHotelDetails(hotel),
                    );
                  }, childCount: (_displayedHotels.length * 2) - 1),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class SearchSection extends StatelessWidget {
  final HotelSearchQuery query;

  const SearchSection({super.key, required this.query});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.background,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.shadow,
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const HotelCircleIcon(icon: Icons.location_on, size: 42),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          query.city,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${_formatDate(query.checkIn)} - ${_formatDate(query.checkOut)} | ${query.adults} Adult${query.adults > 1 ? 's' : ''}${query.children > 0 ? ', ${query.children} Child${query.children > 1 ? 'ren' : ''}' : ''} | ${query.rooms} Room${query.rooms > 1 ? 's' : ''}${query.hours > 0 ? ', ${query.hours} Hour${query.hours > 1 ? 's' : ''}' : ''}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      query.hours > 0
                          ? '${query.nights}N / ${query.hours}H'
                          : '${query.nights}N',
                      style: const TextStyle(
                        color: AppColors.success,
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FilterRow extends StatelessWidget {
  final String selectedSort;
  final int? resultCount;
  final ValueChanged<String> onSortSelected;
  final VoidCallback onFilterTap;

  const FilterRow({
    super.key,
    required this.selectedSort,
    required this.resultCount,
    required this.onSortSelected,
    required this.onFilterTap,
  });

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.background,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
        child: Column(
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Top Rated Hotels',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                if (resultCount != null)
                  Text(
                    '$resultCount found',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ['Recommended', 'Price', 'Rating'].map((sort) {
                        final selected = sort == selectedSort;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            selected: selected,
                            label: Text(sort),
                            onSelected: (_) => onSortSelected(sort),
                            selectedColor: AppColors.iconColor,
                            backgroundColor: AppColors.card,
                            labelStyle: TextStyle(
                              color: selected
                                  ? AppColors.textLight
                                  : AppColors.textSecondary,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                            side: BorderSide(
                              color: selected
                                  ? AppColors.iconColor
                                  : AppColors.border,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: onFilterTap,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3E5F5),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFF8E24AA)),
                    ),
                    child: const Text(
                      'Filter',
                      style: TextStyle(
                        color: Color(0xFF8E24AA),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HotelLoadingSliver extends StatelessWidget {
  const _HotelLoadingSliver();

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate((_, i) {
          if (i.isOdd) return const SizedBox(height: 12);
          return Container(
            height: 138,
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 108,
                  height: 112,
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _LoadingLine(width: double.infinity),
                      const SizedBox(height: 10),
                      const _LoadingLine(width: 150),
                      const Spacer(),
                      const _LoadingLine(width: 90),
                      const SizedBox(height: 8),
                      const _LoadingLine(width: 120),
                    ],
                  ),
                ),
              ],
            ),
          );
        }, childCount: 7),
      ),
    );
  }
}

class _EmptyHotelsMessage extends StatelessWidget {
  const _EmptyHotelsMessage();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const HotelCircleIcon(icon: Icons.search_off, size: 52),
            const SizedBox(height: 12),
            const Text(
              'No hotels match your filters',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Try a higher price range or a lower rating.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingLine extends StatelessWidget {
  final double width;

  const _LoadingLine({required this.width});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 12,
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }
}

class HotelCityData {
  static List<HotelModel> hotelsForCity(String city) {
    final key = city.trim().toLowerCase();
    final data = _cityHotels[key] ?? _cityHotels[_aliases[key]] ?? _fallback;
    return data.map(_hotelFromData).toList();
  }

  static List<HotelModel> topHotelsForCity(String city) {
    final filteredHotels = hotelsForCity(city);
    filteredHotels.sort((a, b) => b.rating.compareTo(a.rating));
    return filteredHotels.take(10).toList();
  }

  static final Map<String, String> _aliases = {
    'new delhi': 'delhi',
    'bangalore': 'bengaluru',
  };

  static final List<_HotelSeed> _fallback = _cityHotels['goa']!;

  static final Map<String, List<_HotelSeed>> _cityHotels = {
    'goa': [
      _HotelSeed(
        id: 'goa-resort-rio',
        name: 'Resort Rio',
        location: 'Calangute, Goa',
        price: 2799,
        rating: 4.5,
        reviews: 1840,
        image:
            'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=900',
      ),
      _HotelSeed(
        id: 'goa-sea-view',
        name: 'Sea View Resort',
        location: 'Baga, Goa',
        price: 3499,
        rating: 4.2,
        reviews: 1216,
        image:
            'https://images.unsplash.com/photo-1571896349842-33c89424de2d?w=900',
      ),
      _HotelSeed(
        id: 'goa-palm-grove',
        name: 'Palm Grove Hotel',
        location: 'Candolim, Goa',
        price: 1999,
        rating: 4.1,
        reviews: 876,
        image:
            'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=900',
      ),
    ],
    'delhi': [
      _HotelSeed(
        id: 'delhi-leela',
        name: 'The Leela Palace',
        location: 'Chanakyapuri, Delhi',
        price: 8999,
        rating: 4.7,
        reviews: 2210,
        image:
            'https://images.unsplash.com/photo-1564501049412-61c2a3083791?w=900',
      ),
      _HotelSeed(
        id: 'delhi-park',
        name: 'The Park New Delhi',
        location: 'Connaught Place, Delhi',
        price: 4399,
        rating: 4.2,
        reviews: 1422,
        image:
            'https://images.unsplash.com/photo-1551882547-ff40c63fe5fa?w=900',
      ),
      _HotelSeed(
        id: 'delhi-city-inn',
        name: 'City Inn Suites',
        location: 'Karol Bagh, Delhi',
        price: 2299,
        rating: 4.0,
        reviews: 744,
        image:
            'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=900',
      ),
    ],
    'mumbai': [
      _HotelSeed(
        id: 'mumbai-taj',
        name: 'The Taj Mahal Palace',
        location: 'Colaba, Mumbai',
        price: 9999,
        rating: 4.8,
        reviews: 3254,
        image:
            'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=900',
      ),
      _HotelSeed(
        id: 'mumbai-marine',
        name: 'Marine Drive Grand',
        location: 'Marine Drive, Mumbai',
        price: 5499,
        rating: 4.4,
        reviews: 1632,
        image:
            'https://images.unsplash.com/photo-1542314831-068cd1dbfeeb?w=900',
      ),
      _HotelSeed(
        id: 'mumbai-palm',
        name: 'Palm Grove Hotel',
        location: 'Juhu, Mumbai',
        price: 3199,
        rating: 4.1,
        reviews: 918,
        image:
            'https://images.unsplash.com/photo-1578683010236-d716f9a3f461?w=900',
      ),
    ],
    'jaipur': [
      _HotelSeed(
        id: 'jaipur-raj-palace',
        name: 'Raj Palace Resort',
        location: 'Amer Road, Jaipur',
        price: 4599,
        rating: 4.6,
        reviews: 1378,
        image:
            'https://images.unsplash.com/photo-1584132967334-10e028bd69f7?w=900',
      ),
      _HotelSeed(
        id: 'jaipur-pink-city',
        name: 'Pink City Heritage Hotel',
        location: 'MI Road, Jaipur',
        price: 2499,
        rating: 4.2,
        reviews: 820,
        image:
            'https://images.unsplash.com/photo-1582719508461-905c673771fd?w=900',
      ),
      _HotelSeed(
        id: 'jaipur-aravali',
        name: 'Aravali Grand',
        location: 'C Scheme, Jaipur',
        price: 2999,
        rating: 4.3,
        reviews: 954,
        image:
            'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=900',
      ),
    ],
    'bengaluru': [
      _HotelSeed(
        id: 'bengaluru-itc',
        name: 'ITC Gardenia',
        location: 'Residency Road, Bengaluru',
        price: 6299,
        rating: 4.6,
        reviews: 1872,
        image:
            'https://images.unsplash.com/photo-1542314831-068cd1dbfeeb?w=900',
      ),
      _HotelSeed(
        id: 'bengaluru-tech-park',
        name: 'Tech Park Suites',
        location: 'Whitefield, Bengaluru',
        price: 2899,
        rating: 4.1,
        reviews: 760,
        image:
            'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=900',
      ),
      _HotelSeed(
        id: 'bengaluru-orchid',
        name: 'Orchid Business Hotel',
        location: 'Indiranagar, Bengaluru',
        price: 3499,
        rating: 4.3,
        reviews: 1018,
        image:
            'https://images.unsplash.com/photo-1551882547-ff40c63fe5fa?w=900',
      ),
    ],
    'chennai': [
      _HotelSeed(
        id: 'chennai-marina',
        name: 'Marina Bay Hotel',
        location: 'Mylapore, Chennai',
        price: 3299,
        rating: 4.2,
        reviews: 930,
        image:
            'https://images.unsplash.com/photo-1571896349842-33c89424de2d?w=900',
      ),
      _HotelSeed(
        id: 'chennai-southern',
        name: 'Southern Grand',
        location: 'T Nagar, Chennai',
        price: 2699,
        rating: 4.0,
        reviews: 682,
        image:
            'https://images.unsplash.com/photo-1564501049412-61c2a3083791?w=900',
      ),
      _HotelSeed(
        id: 'chennai-coast',
        name: 'Coastline Residency',
        location: 'ECR, Chennai',
        price: 3999,
        rating: 4.4,
        reviews: 1044,
        image:
            'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=900',
      ),
    ],
    'hyderabad': [
      _HotelSeed(
        id: 'hyderabad-pearl',
        name: 'Pearl City Hotel',
        location: 'Banjara Hills, Hyderabad',
        price: 3499,
        rating: 4.3,
        reviews: 1120,
        image:
            'https://images.unsplash.com/photo-1551882547-ff40c63fe5fa?w=900',
      ),
      _HotelSeed(
        id: 'hyderabad-hitech',
        name: 'Hitech City Inn',
        location: 'HITEC City, Hyderabad',
        price: 2899,
        rating: 4.1,
        reviews: 854,
        image:
            'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=900',
      ),
      _HotelSeed(
        id: 'hyderabad-lakeview',
        name: 'Lakeview Grand',
        location: 'Hussain Sagar, Hyderabad',
        price: 4299,
        rating: 4.5,
        reviews: 1304,
        image:
            'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=900',
      ),
    ],
    'kolkata': [
      _HotelSeed(
        id: 'kolkata-heritage',
        name: 'Heritage Bengal Hotel',
        location: 'Park Street, Kolkata',
        price: 3199,
        rating: 4.2,
        reviews: 986,
        image:
            'https://images.unsplash.com/photo-1564501049412-61c2a3083791?w=900',
      ),
      _HotelSeed(
        id: 'kolkata-howrah',
        name: 'Howrah View Residency',
        location: 'Esplanade, Kolkata',
        price: 2199,
        rating: 4.0,
        reviews: 640,
        image:
            'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=900',
      ),
      _HotelSeed(
        id: 'kolkata-riverfront',
        name: 'Riverfront Suites',
        location: 'Princep Ghat, Kolkata',
        price: 3799,
        rating: 4.4,
        reviews: 1118,
        image:
            'https://images.unsplash.com/photo-1578683010236-d716f9a3f461?w=900',
      ),
    ],
    'udaipur': [
      _HotelSeed(
        id: 'udaipur-lake-palace',
        name: 'Lake Palace Retreat',
        location: 'Lake Pichola, Udaipur',
        price: 6999,
        rating: 4.7,
        reviews: 1508,
        image:
            'https://images.unsplash.com/photo-1584132967334-10e028bd69f7?w=900',
      ),
      _HotelSeed(
        id: 'udaipur-royal',
        name: 'Royal Haveli',
        location: 'City Palace Road, Udaipur',
        price: 3599,
        rating: 4.3,
        reviews: 932,
        image:
            'https://images.unsplash.com/photo-1582719508461-905c673771fd?w=900',
      ),
      _HotelSeed(
        id: 'udaipur-aravalli',
        name: 'Aravalli Lake View',
        location: 'Fateh Sagar, Udaipur',
        price: 4299,
        rating: 4.5,
        reviews: 1202,
        image:
            'https://images.unsplash.com/photo-1571896349842-33c89424de2d?w=900',
      ),
    ],
    'agra': [
      _HotelSeed(
        id: 'agra-taj-view',
        name: 'Taj View Resort',
        location: 'Tajganj, Agra',
        price: 3999,
        rating: 4.4,
        reviews: 1226,
        image:
            'https://images.unsplash.com/photo-1564501049412-61c2a3083791?w=900',
      ),
      _HotelSeed(
        id: 'agra-mughal',
        name: 'Mughal Heritage Hotel',
        location: 'Fatehabad Road, Agra',
        price: 2899,
        rating: 4.1,
        reviews: 812,
        image:
            'https://images.unsplash.com/photo-1551882547-ff40c63fe5fa?w=900',
      ),
      _HotelSeed(
        id: 'agra-yamuna',
        name: 'Yamuna Grand',
        location: 'Civil Lines, Agra',
        price: 2399,
        rating: 4.0,
        reviews: 654,
        image:
            'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=900',
      ),
    ],
  };

  static HotelModel _hotelFromData(_HotelSeed seed) {
    return HotelModel(
      id: seed.id,
      name: seed.name,
      location: seed.location,
      city: seed.location.split(',').last.trim(),
      country: 'India',
      address: seed.location,
      rating: seed.rating,
      reviewCount: seed.reviews,
      pricePerNight: seed.price,
      currency: '\u20B9',
      images: [seed.image],
      description:
          '${seed.name} is a comfortable stay near ${seed.location}, with clean rooms, warm service, and easy access to popular city spots.',
      amenities: const [
        'Free WiFi',
        'Breakfast',
        'AC',
        'Room Service',
        'Parking',
        'Restaurant',
      ],
      category: seed.name.toLowerCase().contains('resort')
          ? HotelCategory.resort
          : HotelCategory.hotel,
      starRating: seed.rating >= 4.5 ? 5 : 4,
      distanceFromCenter: 1.2 + (seed.price % 7) / 2,
      geoLocation: const GeoLocation(latitude: 20.5937, longitude: 78.9629),
      roomTypes: [
        RoomType(
          id: '${seed.id}-deluxe',
          name: 'Deluxe Room',
          description: 'Well-appointed room with modern essentials',
          price: seed.price,
          maxOccupancy: 2,
          bedCount: 1,
          bedType: 'Queen',
          roomSize: 28,
          amenities: const ['AC', 'TV', 'Free WiFi', 'Tea/Coffee Maker'],
          images: [seed.image],
          availableRooms: 6,
        ),
        RoomType(
          id: '${seed.id}-premium',
          name: 'Premium Room',
          description: 'Spacious room with upgraded amenities',
          price: seed.price + 1200,
          maxOccupancy: 3,
          bedCount: 1,
          bedType: 'King',
          roomSize: 36,
          amenities: const ['AC', 'TV', 'Free WiFi', 'Mini Fridge', 'Balcony'],
          images: [seed.image],
          availableRooms: 3,
        ),
      ],
      policy: const HotelPolicy(
        checkIn: '2:00 PM',
        checkOut: '11:00 AM',
        freeCancellation: true,
        cancellationPolicy: 'Free cancellation up to 24 hours before check-in',
        petsAllowed: false,
        smokingAllowed: false,
        ageRestriction: '18+',
        paymentPolicy: 'Pay now or at hotel',
      ),
    );
  }
}

class _HotelSeed {
  final String id;
  final String name;
  final String location;
  final double price;
  final double rating;
  final int reviews;
  final String image;

  const _HotelSeed({
    required this.id,
    required this.name,
    required this.location,
    required this.price,
    required this.rating,
    required this.reviews,
    required this.image,
  });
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

Route<T> _hotelFlowRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    pageBuilder: (_, __, ___) => page,
    transitionDuration: const Duration(milliseconds: 260),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    transitionsBuilder: (_, animation, __, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOut);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.04, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}
