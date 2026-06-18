// ============================================================
//  hotel_search_screen.dart
//  Search screen — city, dates, guests
// ============================================================

import 'package:cognexiai_safar/features/hotel/models/hotel_model.dart';
import 'package:cognexiai_safar/features/hotel/screens/hotel_detail_screen.dart';
import 'package:cognexiai_safar/features/hotel/screens/hotel_list_screen.dart';
import 'package:cognexiai_safar/features/hotel/theme/hotel_app_theme.dart';
import 'package:cognexiai_safar/features/hotel/widgets/hotel_card_widget.dart';
import 'package:cognexiai_safar/features/hotel/widgets/hotel_circle_icon.dart';
import 'package:flutter/material.dart';

const List<String> _hotelShowcaseImages = [
  'assets/hotel/images/i1.webp',
  'assets/hotel/images/i2.avif',
  'assets/hotel/images/i3.avif',
  'assets/hotel/images/i4.avif',
  'assets/hotel/images/i5.avif',
  'assets/hotel/images/i6.avif',
  'assets/hotel/images/i7.avif',
  'assets/hotel/images/i8.avif',
  'assets/hotel/images/i9.avif',
  'assets/hotel/images/i10.avif',
  'assets/hotel/images/i11.avif',
  'assets/hotel/images/i12.avif',
  'assets/hotel/images/i13.avif',
  'assets/hotel/images/i14.avif',
  'assets/hotel/images/i15.avif',
  'assets/hotel/images/i16.avif',
  'assets/hotel/images/i17.webp',
  'assets/hotel/images/i19.avif',
  'assets/hotel/images/i20.avif',
  'assets/hotel/images/i21.avif',
  'assets/hotel/images/i22.avif',
  'assets/hotel/images/i23.jpg',
  'assets/hotel/images/i24.jpg',
  'assets/hotel/images/i25.avif',
];

const List<String> _hotelVisibleFallbackImages = [
  'assets/hotel/images/i1.webp',
  'assets/hotel/images/i17.webp',
  'assets/hotel/images/i23.jpg',
  'assets/hotel/images/i24.jpg',
  'assets/hotel/images/hotel.jpg',
  'assets/hotel/images/image.png',
  'assets/hotel/images/img0.webp',
  'assets/hotel/images/img00.webp',
  'assets/hotel/images/img11.webp',
  'assets/hotel/images/img2.webp',
  'assets/hotel/images/img3.webp',
  'assets/hotel/images/ace227e2_z.webp',
  'assets/hotel/images/caa4bd9e_z.webp',
  'assets/hotel/images/5b3ab9f6442011ea8f630242ac110004.jpg',
  'assets/hotel/images/201202131811458910-0e3872361f3c11eb9c300242ac110003.webp',
];

String _fallbackHotelImageFor(String image) {
  final index = _hotelShowcaseImages.indexOf(image);
  if (index < 0) {
    return _hotelVisibleFallbackImages.first;
  }
  return _hotelVisibleFallbackImages[
      index % _hotelVisibleFallbackImages.length];
}

String _hotelIdFromTopHotel(Map<String, dynamic> hotel) {
  return hotel["name"].toString().toLowerCase().replaceAll(' ', '-');
}

int _discountPercentForTopHotel(Map<String, dynamic> hotel) {
  const discountsByHotel = {
    'Hotel Taj': 25,
    'Sea Palace Mumbai': 30,
    'Bandra Grand': 18,
    'The Leela': 25,
    'Imperial Residency': 20,
    'Garden City Suites': 30,
    'Tech Park Inn': 18,
    'Beach Bay Resort': 25,
    'Pink City Palace': 20,
    'Marina Comforts': 18,
    'Pearl City Hotel': 25,
    'Victoria Stay': 20,
    'Lake View Haveli': 30,
    'Taj Vista Hotel': 18,
  };

  return discountsByHotel[hotel["name"].toString()] ?? 20;
}

double _originalPriceForTopHotel(Map<String, dynamic> hotel) {
  final discountedPrice = (hotel["price"] as num).toDouble();
  final discount = _discountPercentForTopHotel(hotel);
  return discountedPrice / (1 - (discount / 100));
}

class HotelSearchScreen extends StatefulWidget {
  static const String defaultCity = 'Mumbai';
  final String selectedCity;

  const HotelSearchScreen({super.key, this.selectedCity = ''});

  @override
  State<HotelSearchScreen> createState() => _HotelSearchScreenState();
}

class _HotelSearchScreenState extends State<HotelSearchScreen> {
  final TextEditingController _cityController = TextEditingController();
  DateTime _checkIn = DateTime.now().add(const Duration(days: 1));
  DateTime _checkOut = DateTime.now().add(const Duration(days: 2));
  int _adults = 2;
  int _children = 0;
  int _rooms = 1;
  int _hours = 0;
  String selectedCity = "";
  String? _selectedDestinationChip;
  bool _isOpeningTopHotel = false;

  final List<String> _popularCities = [
    'Mumbai',
    'Delhi',
    'Bengaluru',
    'Goa',
    'Jaipur',
    'Chennai',
    'Hyderabad',
    'Kolkata',
    'Udaipur',
    'Agra',
  ];

  @override
  void initState() {
    super.initState();
    final initialCity = widget.selectedCity.trim().isEmpty
        ? HotelSearchScreen.defaultCity
        : widget.selectedCity.trim();
    selectedCity = initialCity;
    _cityController.text = initialCity;
    _selectedDestinationChip =
        _popularCities.contains(initialCity) ? initialCity : null;
  }

  final List<Map<String, dynamic>> hotels = [
    {
      "city": "Mumbai",
      "name": "Hotel Taj",
      "location": "Colaba",
      "price": 4999,
      "rating": 4.5,
      "image": _hotelShowcaseImages[0],
    },
    {
      "city": "Mumbai",
      "name": "Sea Palace Mumbai",
      "location": "Marine Drive",
      "price": 6299,
      "rating": 4.8,
      "image": _hotelShowcaseImages[1],
    },
    {
      "city": "Mumbai",
      "name": "Bandra Grand",
      "location": "Bandra West",
      "price": 4199,
      "rating": 4.3,
      "image": _hotelShowcaseImages[2],
    },
    {
      "city": "Delhi",
      "name": "The Leela",
      "location": "Chanakyapuri",
      "price": 8999,
      "rating": 4.7,
      "image": _hotelShowcaseImages[3],
    },
    {
      "city": "Delhi",
      "name": "Imperial Residency",
      "location": "Connaught Place",
      "price": 6899,
      "rating": 4.6,
      "image": _hotelShowcaseImages[4],
    },
    {
      "city": "Bengaluru",
      "name": "Garden City Suites",
      "location": "MG Road",
      "price": 5499,
      "rating": 4.6,
      "image": _hotelShowcaseImages[5],
    },
    {
      "city": "Bengaluru",
      "name": "Tech Park Inn",
      "location": "Whitefield",
      "price": 3899,
      "rating": 4.2,
      "image": _hotelShowcaseImages[6],
    },
    {
      "city": "Goa",
      "name": "Beach Bay Resort",
      "location": "Calangute",
      "price": 7499,
      "rating": 4.8,
      "image": _hotelShowcaseImages[7],
    },
    {
      "city": "Jaipur",
      "name": "Pink City Palace",
      "location": "C Scheme",
      "price": 4599,
      "rating": 4.4,
      "image": _hotelShowcaseImages[8],
    },
    {
      "city": "Chennai",
      "name": "Marina Comforts",
      "location": "T Nagar",
      "price": 3999,
      "rating": 4.3,
      "image": _hotelShowcaseImages[9],
    },
    {
      "city": "Hyderabad",
      "name": "Pearl City Hotel",
      "location": "Banjara Hills",
      "price": 5299,
      "rating": 4.5,
      "image": _hotelShowcaseImages[10],
    },
    {
      "city": "Kolkata",
      "name": "Victoria Stay",
      "location": "Park Street",
      "price": 3599,
      "rating": 4.2,
      "image": _hotelShowcaseImages[11],
    },
    {
      "city": "Udaipur",
      "name": "Lake View Haveli",
      "location": "Pichola",
      "price": 7999,
      "rating": 4.9,
      "image": _hotelShowcaseImages[12],
    },
    {
      "city": "Agra",
      "name": "Taj Vista Hotel",
      "location": "Fatehabad Road",
      "price": 4299,
      "rating": 4.4,
      "image": _hotelShowcaseImages[13],
    },
  ];

  List<Map<String, dynamic>> get _topHotels {
    final filteredHotels =
        hotels.where((h) => h["city"] == selectedCity).toList();
    filteredHotels.sort((a, b) => b["rating"].compareTo(a["rating"]));
    return filteredHotels.take(10).toList();
  }

  List<Map<String, dynamic>> get _discountedHotels =>
      hotels.where((hotel) => _discountPercentForTopHotel(hotel) > 0).toList();

  int get _nights => _checkOut.difference(_checkIn).inDays;

  String get _guestSummary {
    final parts = ['$_adults Adult${_adults > 1 ? 's' : ''}'];
    if (_children > 0) {
      parts.add('$_children Child${_children > 1 ? 'ren' : ''}');
    }
    parts.add('$_rooms Room${_rooms > 1 ? 's' : ''}');
    if (_hours > 0) {
      parts.add('$_hours Hour${_hours > 1 ? 's' : ''}');
    }
    return parts.join(', ');
  }

  Widget _buildDurationBadge(String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: AppColors.circleBg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: TextStyle(
              color: AppColors.iconColor,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: AppColors.iconColor,
              fontWeight: FontWeight.w700,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Card
            Container(
              width: double.infinity,
              height: 68,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(
                  color: const Color(0xFFE0E0E0),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const Padding(
                          padding: EdgeInsets.all(8),
                          child: Icon(
                            Icons.arrow_back_ios_new,
                            color: Colors.black,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                    const Center(
                      child: Text(
                        'Hotel',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 8),

            // Search Card
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          border: Border.all(color: AppColors.border, width: 1.2),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // City Input
                            _SearchField(
                              label: 'City / Destination',
                              icon: Icons.location_on,
                              value: _cityController.text.isEmpty
                                  ? 'Where are you going?'
                                  : _cityController.text,
                              valueColor: _cityController.text.isEmpty
                                  ? AppColors.textSecondary
                                  : AppColors.textPrimary,
                              onTap: () => _showCityPicker(),
                            ),
                            const SizedBox(height: 12),

                            // Dates Row
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: _SearchField(
                                    label: 'Check-in',
                                    icon: Icons.calendar_today,
                                    value: _formatDate(_checkIn),
                                    onTap: () => _pickDate(isCheckIn: true),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _buildDurationBadge(
                                      '$_nights',
                                      'Night${_nights > 1 ? 's' : ''}',
                                    ),
                                    const SizedBox(height: 10),
                                    _buildDurationBadge(
                                      '$_hours',
                                      'Hour${_hours > 1 ? 's' : ''}',
                                    ),
                                  ],
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _SearchField(
                                    label: 'Check-out',
                                    icon: Icons.calendar_today_outlined,
                                    value: _formatDate(_checkOut),
                                    onTap: () => _pickDate(isCheckIn: false),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // Guests
                            _SearchField(
                              label: 'Guests & Rooms',
                              icon: Icons.people,
                              value: _guestSummary,
                              onTap: () => _showGuestPicker(),
                            ),
                            const SizedBox(height: 14),
                            _SearchHotelsButton(onTap: _searchHotels),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          border: Border.all(color: AppColors.border, width: 1.2),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const _HotelPromoBanner(),
                      ),

                      const SizedBox(height: 10),

                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          border: Border.all(color: AppColors.border, width: 1.2),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Popular Destinations',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                TextButton(
                                  onPressed: _openAllDestinations,
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppColors.iconColor,
                                    padding:
                                        const EdgeInsets.symmetric(horizontal: 4),
                                  ),
                                  child: const Text(
                                    'View All \u2192',
                                    style: TextStyle(fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              height: 46,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: _popularCities.length,
                                itemBuilder: (_, i) {
                                  final city = _popularCities[i];
                                  return Padding(
                                    padding: EdgeInsets.only(
                                      right:
                                          i == _popularCities.length - 1 ? 0 : 10,
                                    ),
                                    child: _DestinationChip(
                                      city: city,
                                      isSelected:
                                          _selectedDestinationChip == city,
                                      onTap: () => _openHotelsForCity(city),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),
                      if (selectedCity.isNotEmpty)
                        _TopHotelsSection(
                          selectedCity: selectedCity,
                          hotels: _topHotels,
                          onOpenHotel: _openTopHotelDetails,
                        ),
                    ],
                  ),
            ),
            ),
          ],
        ),
      ),
    );
  }

  void _searchHotels() {
    final city = _cityController.text.trim();
    if (city.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a destination')),
      );
      return;
    }

    final query = HotelSearchQuery(
      city: city,
      checkIn: _checkIn,
      checkOut: _checkOut,
      adults: _adults,
      children: _children,
      rooms: _rooms,
      hours: _hours,
    );
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => HotelListScreen(query: query)),
    );
  }

  void _openHotelsForCity(String city) {
    setState(() {
      selectedCity = city;
      _cityController.text = city;
      _selectedDestinationChip = city;
    });
  }

  void _openAllDestinations() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AllDiscountedHotelsScreen(
          hotels: _discountedHotels,
        ),
      ),
    );
  }

  void _openTopHotelDetails(Map<String, dynamic> hotel) {
    if (_isOpeningTopHotel) return;
    _isOpeningTopHotel = true;

    final selectedHotel = _hotelFromTopHotel(hotel);
    Navigator.of(context)
        .push(
      _hotelFlowRoute(
        HotelDetailScreen(
          hotel: selectedHotel,
          query: _queryForTopHotel(hotel),
        ),
      ),
    )
        .whenComplete(() {
      if (mounted) {
        _isOpeningTopHotel = false;
      }
    });
  }

  HotelModel _hotelFromTopHotel(Map<String, dynamic> hotel) {
    final price = (hotel["price"] as num).toDouble();
    final image = _fallbackHotelImageFor(hotel["image"].toString());
    return HotelModel(
      id: _hotelIdFromTopHotel(hotel),
      name: hotel["name"].toString(),
      city: hotel["city"].toString(),
      location: hotel["location"].toString(),
      address: hotel["location"].toString(),
      country: 'India',
      category: HotelCategory.hotel,
      description: 'Luxury hotel with premium facilities.',
      rating: (hotel["rating"] as num).toDouble(),
      reviewCount: 120,
      starRating: 5,
      pricePerNight: price,
      images: [image],
      amenities: const [
        'Free WiFi',
        'Parking',
        'Restaurant',
        'Swimming Pool',
        'Breakfast',
      ],
      imageCategories: {},
      geoLocation: const GeoLocation(
        latitude: 19.0760,
        longitude: 72.8777,
      ),
      policy: const HotelPolicy(
        checkIn: '2:00 PM',
        checkOut: '11:00 AM',
        freeCancellation: true,
        cancellationPolicy: 'Free cancellation available',
        petsAllowed: false,
        smokingAllowed: false,
        ageRestriction: '18+',
        paymentPolicy: 'Pay at hotel',
      ),
      roomTypes: [
        RoomType(
          id: 'r1',
          name: 'Deluxe Room',
          description: 'Luxury deluxe room with premium facilities',
          price: price,
          availableRooms: 4,
          maxOccupancy: 2,
          roomSize: 220,
          bedCount: 1,
          bedType: 'King Bed',
          amenities: const ['AC', 'WiFi', 'TV', 'Breakfast'],
          images: [image],
        ),
      ],
      distanceFromCenter: 2.5,
    );
  }

  HotelSearchQuery _queryForTopHotel(Map<String, dynamic> hotel) {
    return HotelSearchQuery(
      city: hotel["city"].toString(),
      checkIn: _checkIn,
      checkOut: _checkOut,
      adults: _adults,
      children: _children,
      rooms: _rooms,
      hours: _hours,
    );
  }

  Future<void> _pickDate({required bool isCheckIn}) async {
    final initial = isCheckIn ? _checkIn : _checkOut;
    final first =
        isCheckIn ? DateTime.now() : _checkIn.add(const Duration(days: 1));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(primary: AppColors.iconColor),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        if (isCheckIn) {
          _checkIn = picked;
          if (_checkOut.isBefore(_checkIn.add(const Duration(days: 1)))) {
            _checkOut = _checkIn.add(const Duration(days: 1));
          }
        } else {
          _checkOut = picked;
        }
      });
    }
  }

  void _showCityPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          maxChildSize: 0.9,
          minChildSize: 0.4,
          expand: false,
          builder: (_, scrollController) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Select Destination',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _cityController,
                    autofocus: true,
                    decoration: InputDecoration(
                      hintText: 'Search city...',
                      prefixIcon: const Padding(
                        padding: EdgeInsets.all(8),
                        child: HotelCircleIcon(
                          icon: Icons.search,
                          size: 34,
                          iconSize: 17,
                        ),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: AppColors.iconColor,
                          width: 2,
                        ),
                      ),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Popular Cities',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: ListView.separated(
                      controller: scrollController,
                      itemCount: _popularCities.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (_, i) {
                        return ListTile(
                          leading: const HotelCircleIcon(
                            icon: Icons.location_city,
                          ),
                          title: Text(_popularCities[i]),
                          onTap: () {
                            final city = _popularCities[i];
                            setState(
                              () {
                                selectedCity = city;
                                _cityController.text = city;
                                _selectedDestinationChip = city;
                              },
                            );
                            Navigator.pop(context);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showGuestPicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setModalState) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Guests & Rooms',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 24),
                _GuestCounter(
                  label: 'Adults',
                  sublabel: '12 years and above',
                  value: _adults,
                  min: 1,
                  onChanged: (v) =>
                      setModalState(() => setState(() => _adults = v)),
                ),
                const Divider(),
                _GuestCounter(
                  label: 'Children',
                  sublabel: '0 - 11 years',
                  value: _children,
                  min: 0,
                  onChanged: (v) => setModalState(
                    () => setState(() => _children = v),
                  ),
                ),
                const Divider(),
                _GuestCounter(
                  label: 'Rooms',
                  sublabel: '',
                  value: _rooms,
                  min: 1,
                  onChanged: (v) =>
                      setModalState(() => setState(() => _rooms = v)),
                ),
                const Divider(),
                _GuestCounter(
                  label: 'Hours',
                  sublabel: 'For hourly booking',
                  value: _hours,
                  min: 0,
                  onChanged: (v) =>
                      setModalState(() => setState(() => _hours = v)),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.iconColor,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Done',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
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
    return '${date.day} ${months[date.month]}, ${date.year}';
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }
}

class _HotelPromoBanner extends StatelessWidget {
  const _HotelPromoBanner();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bannerHeight = constraints.maxWidth < 360 ? 128.0 : 140.0;

        return Container(
          width: double.infinity,
          height: bannerHeight,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(
              'assets/hotel/images/hotel.jpg',
              width: double.infinity,
              height: bannerHeight,
              fit: BoxFit.cover,
              alignment: Alignment.center,
            ),
          ),
        );
      },
    );
  }
}

class _SearchHotelsButton extends StatelessWidget {
  final VoidCallback onTap;

  const _SearchHotelsButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: MediaQuery.of(context).size.width * 0.7,
        height: 50,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF8E24AA), Color(0xFFA64DB6)],
            ),
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF8E24AA).withValues(alpha: 0.28),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Material(
            color: AppColors.transparent,
            borderRadius: BorderRadius.circular(25),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(25),
              child: const Center(
                child: Text(
                  'SEARCH',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DestinationChip extends StatelessWidget {
  final String city;
  final bool isSelected;
  final VoidCallback onTap;

  const _DestinationChip({
    required this.city,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? AppColors.iconColor : AppColors.circleBg,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          constraints: const BoxConstraints(minWidth: 92),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isSelected ? AppColors.iconColor : AppColors.circleBg,
            ),
          ),
          child: Center(
            child: Text(
              city,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isSelected ? AppColors.textLight : AppColors.iconColor,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TopHotelsSection extends StatelessWidget {
  final String selectedCity;
  final List<Map<String, dynamic>> hotels;
  final ValueChanged<Map<String, dynamic>> onOpenHotel;

  const _TopHotelsSection({
    required this.selectedCity,
    required this.hotels,
    required this.onOpenHotel,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Top Rated Hotels in $selectedCity',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        if (hotels.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              'No hotels available for $selectedCity yet.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
          )
        else
          ...hotels.map(
            (hotel) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _TopHotelCard(
                hotel: hotel,
                onTap: () => onOpenHotel(hotel),
              ),
            ),
          ),
      ],
    );
  }
}

class _TopHotelCard extends StatelessWidget {
  final Map<String, dynamic> hotel;
  final VoidCallback? onTap;

  const _TopHotelCard({
    required this.hotel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final price = hotel["price"] as int;
    final discountPercent = _discountPercentForTopHotel(hotel);
    final isDiscounted = discountPercent > 0;
    return HotelCardWidget(
      image: _fallbackHotelImageFor(hotel["image"].toString()),
      name: hotel["name"].toString(),
      location: hotel["location"].toString(),
      rating: (hotel["rating"] as num).toDouble(),
      price: price.toDouble(),
      originalPrice: _originalPriceForTopHotel(hotel),
      discountPercent: discountPercent,
      absorbOfferTaps: true,
      onTap: isDiscounted ? null : onTap,
    );
  }
}

class AllDiscountedHotelsScreen extends StatelessWidget {
  final List<Map<String, dynamic>> hotels;

  const AllDiscountedHotelsScreen({
    super.key,
    required this.hotels,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Popular Hotel Offers',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: hotels.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final hotel = hotels[index];
          final price = (hotel["price"] as num).toDouble();
          return HotelCardWidget(
            image: _fallbackHotelImageFor(hotel["image"].toString()),
            name: hotel["name"].toString(),
            location: '${hotel["location"]}, ${hotel["city"]}',
            rating: (hotel["rating"] as num).toDouble(),
            price: price,
            originalPrice: _originalPriceForTopHotel(hotel),
            discountPercent: _discountPercentForTopHotel(hotel),
            absorbOfferTaps: true,
            onTap: null,
          );
        },
      ),
    );
  }
}

class AllDestinationsScreen extends StatelessWidget {
  final List<String> destinations;

  const AllDestinationsScreen({super.key, required this.destinations});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'All Destinations',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: destinations.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final city = destinations[index];
          return Container(
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: ListTile(
              leading: const HotelCircleIcon(icon: Icons.location_city),
              title: Text(
                city,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => HotelSearchScreen(selectedCity: city),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

// ---- Guest Counter Widget ----
class _GuestCounter extends StatelessWidget {
  final String label;
  final String sublabel;
  final int value;
  final int min;
  final Function(int) onChanged;

  const _GuestCounter({
    required this.label,
    required this.sublabel,
    required this.value,
    required this.min,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                if (sublabel.isNotEmpty)
                  Text(
                    sublabel,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          Row(
            children: [
              _CounterButton(
                icon: Icons.remove,
                onTap: value > min ? () => onChanged(value - 1) : null,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  '$value',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              _CounterButton(
                icon: Icons.add,
                onTap: value < 10 ? () => onChanged(value + 1) : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CounterButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _CounterButton({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: onTap != null ? AppColors.circleBg : AppColors.background,
          shape: BoxShape.circle,
          border: Border.all(
            color: onTap != null ? AppColors.iconColor : AppColors.border,
          ),
        ),
        child: Icon(
          icon,
          size: 18,
          color: onTap != null ? AppColors.iconColor : AppColors.textSecondary,
        ),
      ),
    );
  }
}

// ---- Reusable Search Field ----
class _SearchField extends StatelessWidget {
  final String label;
  final IconData icon;
  final String value;
  final Color? valueColor;
  final VoidCallback onTap;

  const _SearchField({
    required this.label,
    required this.icon,
    required this.value,
    this.valueColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.zero,
          border: Border.all(color: AppColors.border, width: 1.1),
        ),
        child: Row(
          children: [
            HotelCircleIcon(icon: icon),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: valueColor ?? AppColors.textPrimary,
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
