import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:cognexiai_safar/features/holiday/screens/holiday_package_details_screen.dart';
import 'package:cognexiai_safar/features/holiday/screens/holiday_packages_screen.dart';
import 'package:cognexiai_safar/features/holiday/services/holiday_location_service.dart';
import 'package:cognexiai_safar/features/holiday/theme/holiday_app_theme.dart';
import 'package:cognexiai_safar/features/holiday/utils/holiday_responsive_utils.dart';

class HolidayHomeScreen extends StatefulWidget {
  const HolidayHomeScreen({super.key});

  @override
  State<HolidayHomeScreen> createState() => _HolidayHomeScreenState();
}

class _HolidayHomeScreenState extends State<HolidayHomeScreen> {
  int _selectedCategoryIndex = 3;
  String _startingFrom = '';
  String _travellingTo = '';
  DateTime? _startDate;
  int _rooms = 1;
  int _adults = 2;
  int _children = 0;
  String _selectedDuration = 'Duration';
  String _selectedFlight = 'Flights';
  String _selectedBudget = 'Budget';
  final Set<String> _savedDestinations = <String>{};
  final Set<String> _savedPackages = <String>{};

  static const String _baliImage =
      'assets/holiday/images/holidayimage/bali image.jpg';
  static const String _dubaiImage =
      'assets/holiday/images/holidayimage/dubai image.jpg';
  static const String _maldivesImage =
      'assets/holiday/images/holidayimage/maldives image.jpg';
  static const String _thailandImage =
      'assets/holiday/images/holidayimage/thailend image.jpg';
  static const String _alibaugImage =
      'assets/holiday/images/holidayimage/alibagh.jpg';
  static const String _diuImage = 'assets/holiday/images/holidayimage/Diu.jpg';
  static const String _goaImage = 'assets/holiday/images/holidayimage/goa.jpg';
  static const String _kashmirImage =
      'assets/holiday/images/holidayimage/shimala.jpg';
  static const String _keralaImage =
      'assets/holiday/images/holidayimage/kerla.jpg';
  static const String _manaliImage =
      'assets/holiday/images/holidayimage/manali.jpg';
  static const String _pondicherryImage =
      'assets/holiday/images/holidayimage/pondichereey.jpg';
  static const String _rajasthanImage =
      'assets/holiday/images/holidayimage/rajasthan.jpg';
  static const String _shimlaImage =
      'assets/holiday/images/holidayimage/shimala.jpg';
  static const String _heroImage = _baliImage;

  static const List<_HolidayCategory> _categories = [
    _HolidayCategory('Beach', Icons.beach_access_outlined),
    _HolidayCategory('International', Icons.public_outlined),
    _HolidayCategory('Honeymoon', Icons.favorite_border),
    _HolidayCategory('Family', Icons.family_restroom_outlined),
    _HolidayCategory('Weekend', Icons.weekend_outlined),
    _HolidayCategory('Budget Trips', Icons.savings_outlined),
    _HolidayCategory('Visa-Free Countries', Icons.no_accounts_outlined),
    _HolidayCategory('Top Trending Packages', Icons.trending_up_rounded),
  ];

  static const Map<String, List<_CategoryDestinationGroup>>
      _categoryDestinations = {
    'Beach': [
      _CategoryDestinationGroup('India', [
        'Goa',
        'Andaman & Nicobar',
        'Gokarna',
        'Pondicherry',
        'Kovalam',
        'Varkala',
        'Alibaug',
        'Tarkarli',
        'Diu',
      ]),
      _CategoryDestinationGroup('International', [
        'Maldives',
        'Bali',
        'Phuket',
        'Krabi',
        'Mauritius',
        'Seychelles',
        'Bora Bora',
        'Hawaii',
        'Dubai Beach Resorts',
        'Sri Lanka Beaches',
      ]),
    ],
    'Honeymoon': [
      _CategoryDestinationGroup('India', [
        'Kashmir',
        'Manali',
        'Shimla',
        'Udaipur',
        'Kerala',
        'Goa',
        'Darjeeling',
        'Ooty',
        'Munnar',
      ]),
      _CategoryDestinationGroup('International', [
        'Maldives',
        'Switzerland',
        'Paris',
        'Santorini',
        'Bali',
        'Mauritius',
        'Venice',
        'Dubai',
        'Thailand',
        'Cappadocia Turkey',
      ]),
    ],
    'Family': [
      _CategoryDestinationGroup('India', [
        'Kerala',
        'Rajasthan',
        'Kashmir',
        'Shimla-Manali',
        'Coorg',
        'Mysore',
        'Goa',
        'Rann of Kutch',
        'Andaman',
      ]),
      _CategoryDestinationGroup('International', [
        'Singapore',
        'Dubai',
        'Thailand',
        'Malaysia',
        'Switzerland',
        'London',
        'Japan',
        'Paris',
        'Hong Kong',
        'Australia',
      ]),
    ],
    'International': [
      _CategoryDestinationGroup('Popular Countries', [
        'Dubai (UAE)',
        'Thailand',
        'Singapore',
        'Malaysia',
        'Bali (Indonesia)',
        'Maldives',
        'Switzerland',
        'France',
        'Italy',
        'Japan',
        'Turkey',
        'Vietnam',
        'Australia',
        'New Zealand',
        'South Korea',
      ]),
    ],
    'Weekend': [
      _CategoryDestinationGroup('From Mumbai/Pune', [
        'Lonavala',
        'Mahabaleshwar',
        'Alibaug',
        'Matheran',
        'Igatpuri',
        'Nashik',
        'Goa',
      ]),
      _CategoryDestinationGroup('From Bangalore', [
        'Coorg',
        'Chikmagalur',
        'Ooty',
        'Wayanad',
        'Mysore',
      ]),
      _CategoryDestinationGroup('From Delhi', [
        'Jaipur',
        'Rishikesh',
        'Mussoorie',
        'Agra',
        'Jim Corbett',
      ]),
    ],
  };

  static const List<_Destination> _destinations = [
    _Destination('Bali', 'Starting Rs 24,999', _baliImage),
    _Destination('Maldives', 'Starting Rs 39,999', _maldivesImage),
    _Destination('Dubai', 'Starting Rs 42,999', _dubaiImage),
    _Destination('Thailand', 'Starting Rs 32,999', _thailandImage),
    _Destination('Kashmir', 'Starting Rs 18,999', _kashmirImage),
    _Destination('Goa', 'Starting Rs 12,999', _goaImage),
  ];

  static const List<_Destination> _budgetTrips = [
    _Destination('Goa', 'Under Rs 15,000', _goaImage),
    _Destination('Kashmir', 'Under Rs 20,000', _kashmirImage),
    _Destination('Thailand', 'Under Rs 35,000', _thailandImage),
    _Destination('Dubai', 'Under Rs 50,000', _dubaiImage),
    _Destination('Kerala', 'Under Rs 25,000', _keralaImage),
    _Destination('Rajasthan', 'Under Rs 30,000', _rajasthanImage),
    _Destination('Bali', 'Under Rs 45,000', _baliImage),
  ];

  static const List<_Destination> _visaFreeCountries = [
    _Destination('Maldives', 'Visa on Arrival', _maldivesImage),
    _Destination('Thailand', 'Easy Entry', _thailandImage),
    _Destination('Bali', 'Visa Free Stay', _baliImage),
    _Destination('Dubai', 'Fast Visa Help', _dubaiImage),
    _Destination('Mauritius', 'Visa Free Stay', _maldivesImage),
    _Destination('Seychelles', 'Easy Entry', _baliImage),
    _Destination('Sri Lanka', 'Fast ETA Help', _thailandImage),
  ];

  static const List<_PackageDeal> _packages = [
    _PackageDeal(
      title: 'Bali Delight',
      subtitle: '5N / 6D | Flight + Hotel + Transfer',
      inclusions: ['Breakfast', 'Sightseeing', 'Private Transfer'],
      rating: '4.8 (365)',
      price: 'Rs 45,999',
      oldPrice: 'Rs 60,999',
      imagePath: _baliImage,
    ),
    _PackageDeal(
      title: 'Maldives Getaway',
      subtitle: '4N / 5D | All Inclusive',
      inclusions: ['All Meals', 'Water Sports', 'Resort Stay'],
      rating: '4.7 (248)',
      price: 'Rs 55,999',
      oldPrice: 'Rs 74,999',
      imagePath: _maldivesImage,
    ),
    _PackageDeal(
      title: 'Dubai Explorer',
      subtitle: '5N / 6D | Flight + Hotel + Visa',
      inclusions: ['Breakfast', 'City Tour', 'Desert Safari'],
      rating: '4.6 (187)',
      price: 'Rs 49,999',
      oldPrice: 'Rs 66,999',
      imagePath: _dubaiImage,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final responsive = HolidayResponsiveUtils.of(context);
    final maxWidth = responsive.isDesktop
        ? 980.0
        : responsive.isTablet
            ? 760.0
            : double.infinity;

    return Scaffold(
      backgroundColor: HolidayAppTheme.pageBackground,
      appBar: _appBar(responsive),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  responsive.horizontalPadding,
                  responsive.scaled(8),
                  responsive.horizontalPadding,
                  responsive.scaled(18),
                ),
                sliver: SliverList(
                  delegate: SliverChildListDelegate(
                    [
                      _holidaySearchPanel(responsive),
                      SizedBox(height: responsive.scaled(12)),
                      _heroBanner(responsive),
                      SizedBox(height: responsive.scaled(14)),
                      _categoryScroller(responsive),
                      SizedBox(height: responsive.scaled(16)),
                      _sectionHeader(
                        responsive,
                        'Popular Destinations',
                        onViewAll: _openPopularDestinations,
                      ),
                      SizedBox(height: responsive.scaled(9)),
                      _destinationScroller(responsive),
                      SizedBox(height: responsive.scaled(16)),
                      _sectionHeader(
                        responsive,
                        'Top Trending Packages',
                        onViewAll: () => _openAllPackages(
                          title: 'Top Trending Packages',
                        ),
                      ),
                      SizedBox(height: responsive.scaled(9)),
                      _packageSlider(responsive),
                      SizedBox(height: responsive.scaled(16)),
                      _sectionHeader(
                        responsive,
                        'Budget Trips',
                        onViewAll: _openBudgetTrips,
                      ),
                      SizedBox(height: responsive.scaled(9)),
                      _destinationScroller(
                        responsive,
                        destinations: _budgetTrips,
                      ),
                      SizedBox(height: responsive.scaled(16)),
                      _sectionHeader(
                        responsive,
                        'Visa-Free Countries',
                        onViewAll: _openVisaFreeCountries,
                      ),
                      SizedBox(height: responsive.scaled(9)),
                      _destinationScroller(
                        responsive,
                        destinations: _visaFreeCountries,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _appBar(HolidayResponsiveUtils responsive) => AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF111827),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leadingWidth: responsive.scaled(56),
        title: Text(
          'Holidays',
          style: TextStyle(
            color: const Color(0xFF111827),
            fontSize: responsive.scaled(16),
            fontWeight: FontWeight.w800,
          ),
        ),
        leading: IconButton(
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.zero,
          constraints: BoxConstraints.tightFor(
            width: responsive.scaled(48),
            height: responsive.scaled(48),
          ),
          onPressed: () => Navigator.maybePop(context),
          icon: Icon(
            Icons.arrow_back,
            color: const Color(0xFF111827),
            size: responsive.scaled(responsive.isSmallPhone ? 19 : 21),
          ),
        ),
        actions: [
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: () =>
                _showInfo('Holiday alerts will be available soon.'),
            icon: Icon(Icons.notifications_none, size: responsive.scaled(20)),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: _showSavedDestinations,
            icon: Icon(
              _savedDestinations.isEmpty
                  ? Icons.favorite_border
                  : Icons.favorite,
              color: HolidayAppTheme.primaryGold,
              size: responsive.scaled(20),
            ),
          ),
        ],
      );

  Widget _holidaySearchPanel(HolidayResponsiveUtils responsive) => Container(
        padding: EdgeInsets.all(responsive.scaled(8)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE5E7EB)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF111827).withValues(alpha: 0.05),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _searchFieldTile(
              responsive: responsive,
              icon: Icons.my_location_outlined,
              iconColor: const Color(0xFF111827),
              label: 'STARTING FROM',
              value: _startingFrom,
              placeholder: 'Select pickup location',
              onTap: () => _showCityPicker(
                title: 'Starting From',
                currentValue: _startingFrom,
                onSelected: (city) => setState(() => _startingFrom = city),
              ),
            ),
            SizedBox(height: responsive.scaled(8)),
            _searchFieldTile(
              responsive: responsive,
              icon: Icons.location_on_outlined,
              label: 'TRAVELLING TO',
              value: _travellingTo,
              placeholder: 'Select destination',
              trailing: Icon(
                Icons.camera_alt_outlined,
                color: HolidayAppTheme.primaryGold,
                size: responsive.scaled(21),
              ),
              onTap: () => _showCityPicker(
                title: 'Travelling To',
                currentValue: _travellingTo,
                onSelected: (city) => setState(() => _travellingTo = city),
              ),
            ),
            SizedBox(height: responsive.scaled(8)),
            LayoutBuilder(
              builder: (context, constraints) {
                final gap = responsive.scaled(8);
                final stacked = constraints.maxWidth < 330;
                final dateTile = _searchFieldTile(
                  responsive: responsive,
                  icon: Icons.calendar_month_outlined,
                  label: 'STARTING DATE',
                  value: _startDate == null
                      ? 'Add Travel Date'
                      : DateFormat('dd MMM, EEE').format(_startDate!),
                  onTap: _pickStartDate,
                );
                final guestTile = _searchFieldTile(
                  responsive: responsive,
                  icon: Icons.person_outline,
                  label: 'ROOM & GUESTS',
                  value: _guestSummary,
                  onTap: _showGuestSheet,
                );

                if (stacked) {
                  return Column(
                    children: [
                      dateTile,
                      SizedBox(height: gap),
                      guestTile,
                    ],
                  );
                }

                return Row(
                  children: [
                    Expanded(child: dateTile),
                    SizedBox(width: gap),
                    Expanded(child: guestTile),
                  ],
                );
              },
            ),
            SizedBox(height: responsive.scaled(10)),
            Padding(
              padding: EdgeInsets.only(left: responsive.scaled(2)),
              child: Text(
                'CHOOSE FILTERS (OPTIONAL)',
                style: TextStyle(
                  color: const Color(0xFF6B7280),
                  fontSize: responsive.scaled(9.5),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            SizedBox(height: responsive.scaled(7)),
            LayoutBuilder(
              builder: (context, constraints) {
                final gap = responsive.scaled(8);
                final tileWidth = (constraints.maxWidth - (gap * 3)) / 4;
                return Wrap(
                  spacing: gap,
                  runSpacing: responsive.scaled(8),
                  children: [
                    _filterIconTile(
                      responsive,
                      width: tileWidth,
                      label: 'All Filters',
                      icon: Icons.tune_rounded,
                      selected: true,
                      onTap: _showAllFiltersSheet,
                    ),
                    _filterIconTile(
                      responsive,
                      width: tileWidth,
                      label: _selectedDuration,
                      icon: Icons.calendar_view_week_outlined,
                      onTap: () => _showOptionSheet(
                        title: 'Duration',
                        options: const [
                          'Duration',
                          '3-4 Nights',
                          '5-6 Nights',
                          '7+ Nights',
                        ],
                        currentValue: _selectedDuration,
                        onSelected: (value) =>
                            setState(() => _selectedDuration = value),
                      ),
                    ),
                    _filterIconTile(
                      responsive,
                      width: tileWidth,
                      label: _selectedFlight,
                      icon: Icons.flight_takeoff_rounded,
                      onTap: () => _showOptionSheet(
                        title: 'Flights',
                        options: const [
                          'Flights',
                          'With Flights',
                          'Without Flights',
                        ],
                        currentValue: _selectedFlight,
                        onSelected: (value) =>
                            setState(() => _selectedFlight = value),
                      ),
                    ),
                    _filterIconTile(
                      responsive,
                      width: tileWidth,
                      label: _selectedBudget,
                      icon: Icons.account_balance_wallet_outlined,
                      onTap: () => _showOptionSheet(
                        title: 'Budget',
                        options: const [
                          'Budget',
                          'Under Rs 25k',
                          'Rs 25k-50k',
                          'Rs 50k+',
                        ],
                        currentValue: _selectedBudget,
                        onSelected: (value) =>
                            setState(() => _selectedBudget = value),
                      ),
                    ),
                  ],
                );
              },
            ),
            SizedBox(height: responsive.scaled(10)),
            SizedBox(
              width: double.infinity,
              height: responsive.scaled(42),
              child: FilledButton(
                onPressed: _searchHolidayPackages,
                style: FilledButton.styleFrom(
                  backgroundColor: HolidayAppTheme.primaryGold,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(7),
                  ),
                ),
                child: Text(
                  'SEARCH',
                  style: TextStyle(
                    fontSize: responsive.scaled(13),
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ],
        ),
      );

  Widget _searchFieldTile({
    required HolidayResponsiveUtils responsive,
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback onTap,
    String? placeholder,
    Color? iconColor,
    Widget? trailing,
  }) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          constraints: BoxConstraints(minHeight: responsive.scaled(54)),
          padding: EdgeInsets.symmetric(
            horizontal: responsive.scaled(10),
            vertical: responsive.scaled(8),
          ),
          decoration: BoxDecoration(
            color: const Color(0xFFFAFAFA),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFDADDE3)),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: iconColor ?? const Color(0xFF9CA3AF),
                size: responsive.scaled(19),
              ),
              SizedBox(width: responsive.scaled(9)),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: const Color(0xFF6B7280),
                        fontSize: responsive.scaled(9),
                        fontWeight: FontWeight.w800,
                        height: 1,
                      ),
                    ),
                    SizedBox(height: responsive.scaled(3)),
                    Text(
                      value.trim().isEmpty
                          ? (placeholder ?? 'Select location')
                          : value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: value.trim().isEmpty
                            ? const Color(0xFF64748B)
                            : const Color(0xFF111827),
                        fontSize: responsive.scaled(13),
                        fontWeight: value.trim().isEmpty
                            ? FontWeight.w700
                            : FontWeight.w900,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
              trailing ??
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: const Color(0xFF9CA3AF),
                    size: responsive.scaled(20),
                  ),
            ],
          ),
        ),
      );

  Widget _filterIconTile(
    HolidayResponsiveUtils responsive, {
    required double width,
    required String label,
    required IconData icon,
    required VoidCallback onTap,
    bool selected = false,
  }) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          width: width,
          height: responsive.scaled(58),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: responsive.scaled(30),
                height: responsive.scaled(30),
                decoration: BoxDecoration(
                  color: selected
                      ? HolidayAppTheme.primaryGold
                      : HolidayAppTheme.primaryGoldSoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: selected ? Colors.white : HolidayAppTheme.primaryGold,
                  size: responsive.scaled(16),
                ),
              ),
              SizedBox(height: responsive.scaled(4)),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: const Color(0xFF111827),
                  fontSize: responsive.scaled(9),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      );

  Widget _heroBanner(HolidayResponsiveUtils responsive) => ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: AspectRatio(
          aspectRatio: responsive.isMobile ? 2.05 : 3.2,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(_heroImage, fit: BoxFit.cover),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      HolidayAppTheme.primaryGold.withValues(alpha: 0.95),
                      HolidayAppTheme.primaryGold.withValues(alpha: 0.58),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(responsive.scaled(14)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _tinyPill(responsive, 'LIMITED TIME OFFER'),
                    const Spacer(),
                    Text(
                      'UPTO',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: responsive.scaled(13),
                        fontWeight: FontWeight.w800,
                        height: 1,
                      ),
                    ),
                    Text(
                      '25% OFF',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize:
                            responsive.scaled(responsive.isMobile ? 30 : 38),
                        fontWeight: FontWeight.w900,
                        height: 1,
                      ),
                    ),
                    SizedBox(height: responsive.scaled(3)),
                    Text(
                      'On Holiday Packages',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: responsive.scaled(14),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: responsive.scaled(9)),
                    Wrap(
                      spacing: responsive.scaled(10),
                      runSpacing: responsive.scaled(6),
                      children: const [
                        _HeroCheck('Best Price Guarantee'),
                        _HeroCheck('Secure Booking'),
                        _HeroCheck('24/7 Support'),
                      ],
                    ),
                    SizedBox(height: responsive.scaled(10)),
                    SizedBox(
                      height: responsive.scaled(32),
                      child: FilledButton(
                        onPressed: () => _openPackage(_packages.first),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: HolidayAppTheme.primaryGold,
                          padding: EdgeInsets.symmetric(
                            horizontal: responsive.scaled(16),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        child: Text(
                          'Explore Now',
                          style: TextStyle(
                            fontSize: responsive.scaled(12),
                            fontWeight: FontWeight.w800,
                          ),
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

  Widget _tinyPill(HolidayResponsiveUtils responsive, String label) =>
      Container(
        padding: EdgeInsets.symmetric(
          horizontal: responsive.scaled(8),
          vertical: responsive.scaled(4),
        ),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: Colors.white,
            fontSize: responsive.scaled(8.5),
            fontWeight: FontWeight.w900,
          ),
        ),
      );

  Widget _categoryScroller(HolidayResponsiveUtils responsive) => Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: responsive.scaled(8),
          vertical: responsive.scaled(8),
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFF1F5F9)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF111827).withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final columns = responsive.isMobile ? 4 : 6;
            final gap = responsive.scaled(responsive.isSmallPhone ? 4 : 8);
            final itemWidth =
                (constraints.maxWidth - (gap * (columns - 1))) / columns;

            return Wrap(
              spacing: gap,
              runSpacing: responsive.scaled(8),
              children: List.generate(_categories.length, (index) {
                final category = _categories[index];
                final selected = index == _selectedCategoryIndex;
                return InkWell(
                  onTap: () => _openCategory(index),
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    width: itemWidth,
                    height: responsive.scaled(66),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: responsive.scaled(32),
                          height: responsive.scaled(32),
                          decoration: BoxDecoration(
                            color: selected
                                ? HolidayAppTheme.primaryGoldSoft
                                : Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            category.icon,
                            color: selected
                                ? HolidayAppTheme.primaryGold
                                : const Color(0xFF4B5563),
                            size: responsive.scaled(18),
                          ),
                        ),
                        SizedBox(height: responsive.scaled(5)),
                        Text(
                          category.label,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: selected
                                ? const Color(0xFF111827)
                                : const Color(0xFF374151),
                            fontSize:
                                responsive.scaled(responsive.isSmallPhone
                                    ? 8.2
                                    : 9.2),
                            fontWeight:
                                selected ? FontWeight.w800 : FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            );
          },
        ),
      );

  Widget _sectionHeader(
    HolidayResponsiveUtils responsive,
    String title, {
    bool showViewAll = true,
    VoidCallback? onViewAll,
  }) =>
      Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: const Color(0xFF111827),
                fontSize: responsive.scaled(15),
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          if (showViewAll)
            TextButton(
              onPressed: onViewAll ?? () => _showInfo('Showing all $title'),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF374151),
                padding: EdgeInsets.symmetric(horizontal: responsive.scaled(4)),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'View All',
                style: TextStyle(
                  fontSize: responsive.scaled(11),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      );

  Widget _destinationScroller(
    HolidayResponsiveUtils responsive, {
    List<_Destination>? destinations,
  }) {
    final items = destinations ?? _destinations;
    return SizedBox(
      height: responsive.scaled(116),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => SizedBox(width: responsive.scaled(9)),
        itemBuilder: (context, index) =>
            _destinationCard(responsive, items[index]),
      ),
    );
  }

  Widget _destinationCard(
    HolidayResponsiveUtils responsive,
    _Destination destination,
  ) =>
      InkWell(
        onTap: () => _openDestinationPackage(destination.name),
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: responsive.scaled(responsive.isMobile ? 82 : 108),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(destination.imagePath, fit: BoxFit.cover),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Color(0xB0000000)],
                    ),
                  ),
                ),
                Positioned(
                  left: responsive.scaled(7),
                  right: responsive.scaled(7),
                  bottom: responsive.scaled(7),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        destination.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: responsive.scaled(12),
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        destination.price,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: responsive.scaled(8.5),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );

  Widget _packageSlider(HolidayResponsiveUtils responsive) => SizedBox(
        height: responsive.scaled(responsive.isMobile ? 202 : 224),
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: _packages.length,
          separatorBuilder: (_, __) => SizedBox(width: responsive.scaled(10)),
          itemBuilder: (context, index) => _trendingPackageCard(
            responsive,
            _packages[index],
          ),
        ),
      );

  Widget _trendingPackageCard(
    HolidayResponsiveUtils responsive,
    _PackageDeal package,
  ) =>
      InkWell(
        onTap: () => _openPackage(package),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: responsive.scaled(responsive.isMobile ? 176 : 220),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFF1F5F9)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF111827).withValues(alpha: 0.06),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(8),
                ),
                child: SizedBox(
                  height: responsive.scaled(responsive.isMobile ? 92 : 108),
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(package.imagePath, fit: BoxFit.cover),
                      Positioned(
                        left: responsive.scaled(7),
                        top: responsive.scaled(7),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: responsive.scaled(6),
                            vertical: responsive.scaled(3),
                          ),
                          decoration: BoxDecoration(
                            color: HolidayAppTheme.primaryGold,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            'Trending',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: responsive.scaled(8.5),
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        right: responsive.scaled(7),
                        top: responsive.scaled(7),
                        child: _favoriteCircleButton(
                          responsive,
                          isSaved: _savedPackages.contains(package.title),
                          onTap: () => _toggleSavedPackage(package.title),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(responsive.scaled(9)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      package.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: const Color(0xFF111827),
                        fontSize: responsive.scaled(13),
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: responsive.scaled(3)),
                    Text(
                      package.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: const Color(0xFF6B7280),
                        fontSize: responsive.scaled(9.5),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: responsive.scaled(8)),
                    Row(
                      children: [
                        Icon(
                          Icons.star,
                          color: const Color(0xFFF59E0B),
                          size: responsive.scaled(12),
                        ),
                        SizedBox(width: responsive.scaled(3)),
                        Expanded(
                          child: Text(
                            package.rating,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: const Color(0xFF6B7280),
                              fontSize: responsive.scaled(9.5),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: responsive.scaled(8)),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Text(
                            package.price,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: HolidayAppTheme.primaryGold,
                              fontSize: responsive.scaled(13),
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_rounded,
                          color: HolidayAppTheme.primaryGold,
                          size: responsive.scaled(16),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );

  void _openCategory(int index) {
    final category = _categories[index];
    setState(() => _selectedCategoryIndex = index);

    if (category.label == 'Budget Trips') {
      _openBudgetTrips();
      return;
    }

    if (category.label == 'Visa-Free Countries') {
      _openVisaFreeCountries();
      return;
    }

    if (category.label == 'Top Trending Packages') {
      _openAllPackages(title: 'Top Trending Packages');
      return;
    }

    final groups = _categoryDestinations[category.label];
    if (groups == null || groups.isEmpty) {
      _showInfo('${category.label} holidays will be available soon.');
      return;
    }

    _openCategoryDestinationsPage(category.label, groups);
  }

  void _openCategoryDestinationsPage(
    String title,
    List<_CategoryDestinationGroup> groups, {
    String? initialCategory,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _HolidayDestinationListScreen(
          title: title,
          initialCategory: initialCategory ?? title,
          groups: groups,
          savedDestinations: _savedDestinations,
          imageForDestination: _imageForDestination,
          priceForDestination: _priceForDestination,
          formatIndianPrice: _formatIndianPrice,
          onFavoriteChanged: _toggleSavedDestination,
        ),
      ),
    );
  }

  void _openPopularDestinations() {
    _openCategoryDestinationsPage(
      'Popular Destinations',
      _categoryDestinations.values.expand((groups) => groups).toList(),
      initialCategory: 'Beach',
    );
  }

  void _openBudgetTrips() {
    _openCategoryDestinationsPage(
      'Budget Trips',
      [
        _CategoryDestinationGroup(
          'Budget Trips',
          _budgetTrips.map((destination) => destination.name).toList(),
        ),
      ],
    );
  }

  void _openVisaFreeCountries() {
    _openCategoryDestinationsPage(
      'Visa-Free Countries',
      [
        _CategoryDestinationGroup(
          'Visa-Free Countries',
          _visaFreeCountries.map((destination) => destination.name).toList(),
        ),
      ],
    );
  }

  Future<void> _showCategoryDestinations(
    String title,
    List<_CategoryDestinationGroup> groups,
  ) async {
    final responsive = HolidayResponsiveUtils.of(context);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (sheetContext) => SafeArea(
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.92,
          minChildSize: 0.72,
          maxChildSize: 0.96,
          builder: (context, controller) {
            return StatefulBuilder(
              builder: (context, setSheetState) {
                return ListView(
                  controller: controller,
                  padding: EdgeInsets.fromLTRB(
                    responsive.horizontalPadding,
                    0,
                    responsive.horizontalPadding,
                    responsive.scaled(18),
                  ),
                  children: [
                    Row(
                      children: [
                        Container(
                          width: responsive.scaled(34),
                          height: responsive.scaled(34),
                          decoration: const BoxDecoration(
                            color: HolidayAppTheme.primaryGoldSoft,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _categoryIcon(title),
                            color: HolidayAppTheme.primaryGold,
                            size: responsive.scaled(18),
                          ),
                        ),
                        SizedBox(width: responsive.scaled(9)),
                        Expanded(
                          child: Text(
                            '$title Destinations',
                            style: TextStyle(
                              color: const Color(0xFF111827),
                              fontSize: responsive.scaled(18),
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(sheetContext),
                          icon: Icon(
                            Icons.close_rounded,
                            size: responsive.scaled(20),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: responsive.scaled(10)),
                    ...groups.expand(
                      (group) => group.destinations.map(
                        (destination) => Padding(
                          padding: EdgeInsets.only(
                            bottom: responsive.scaled(8),
                          ),
                          child: _categoryDestinationTile(
                            responsive,
                            destination: destination,
                            groupTitle: group.title,
                            onTap: () {
                              Navigator.pop(sheetContext);
                              _openDestinationPackage(destination);
                            },
                            onFavoriteTap: () {
                              _toggleSavedDestination(destination);
                              setSheetState(() {});
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _categoryDestinationTile(
    HolidayResponsiveUtils responsive, {
    required String destination,
    required String groupTitle,
    required VoidCallback onTap,
    VoidCallback? onFavoriteTap,
  }) {
    final price = _priceForDestination(destination);
    final oldPrice = (price * 1.32).round();
    final discount = (100 - (price / oldPrice * 100)).round();
    final isSaved = _savedDestinations.contains(destination);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: EdgeInsets.all(responsive.scaled(7)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFF1F5F9)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF111827).withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(7),
              child: Image.asset(
                _imageForDestination(destination),
                width: responsive.scaled(58),
                height: responsive.scaled(58),
                fit: BoxFit.cover,
              ),
            ),
            SizedBox(width: responsive.scaled(10)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    destination,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: const Color(0xFF111827),
                      fontSize: responsive.scaled(13),
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: responsive.scaled(2)),
                  Row(
                    children: [
                      Icon(
                        Icons.star,
                        color: const Color(0xFFF59E0B),
                        size: responsive.scaled(11),
                      ),
                      SizedBox(width: responsive.scaled(3)),
                      Expanded(
                        child: Text(
                          '4.8 (365) | $groupTitle',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: const Color(0xFF6B7280),
                            fontSize: responsive.scaled(9.5),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: responsive.scaled(5)),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: responsive.scaled(5),
                    runSpacing: responsive.scaled(2),
                    children: [
                      Text(
                        'Rs ${_formatIndianPrice(price)}',
                        style: TextStyle(
                          color: HolidayAppTheme.primaryGold,
                          fontSize: responsive.scaled(11),
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        'Rs ${_formatIndianPrice(oldPrice)}',
                        style: TextStyle(
                          color: const Color(0xFF9CA3AF),
                          fontSize: responsive.scaled(8.5),
                          decoration: TextDecoration.lineThrough,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '$discount% OFF',
                        style: TextStyle(
                          color: HolidayAppTheme.primaryGold,
                          fontSize: responsive.scaled(8.5),
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                InkResponse(
                  onTap: onFavoriteTap ??
                      () => _toggleSavedDestination(destination),
                  radius: responsive.scaled(18),
                  child: Padding(
                    padding: EdgeInsets.all(responsive.scaled(4)),
                    child: Icon(
                      isSaved ? Icons.favorite : Icons.favorite_border,
                      color: isSaved
                          ? HolidayAppTheme.primaryGold
                          : const Color(0xFFCBD5E1),
                      size: responsive.scaled(18),
                    ),
                  ),
                ),
                SizedBox(height: responsive.scaled(16)),
                Icon(
                  Icons.chevron_right_rounded,
                  color: const Color(0xFFCBD5E1),
                  size: responsive.scaled(20),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _favoriteCircleButton(
    HolidayResponsiveUtils responsive, {
    required bool isSaved,
    required VoidCallback onTap,
  }) =>
      Material(
        color: Colors.white.withValues(alpha: 0.94),
        shape: const CircleBorder(),
        child: InkResponse(
          onTap: onTap,
          radius: responsive.scaled(18),
          containedInkWell: true,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: responsive.scaled(26),
            height: responsive.scaled(26),
            child: Icon(
              isSaved ? Icons.favorite : Icons.favorite_border,
              color: HolidayAppTheme.primaryGold,
              size: responsive.scaled(15),
            ),
          ),
        ),
      );

  String _imageForDestination(String destination) {
    final name = destination.toLowerCase();
    if (name.contains('alibaug') || name.contains('alibagh')) {
      return _alibaugImage;
    }
    if (name.contains('diu')) return _diuImage;
    if (name.contains('goa')) return _goaImage;
    if (name.contains('kashmir')) return _kashmirImage;
    if (name.contains('kerala') || name.contains('munnar')) {
      return _keralaImage;
    }
    if (name.contains('manali') || name.contains('shimla-manali')) {
      return _manaliImage;
    }
    if (name.contains('pondicherry')) return _pondicherryImage;
    if (name.contains('rajasthan') ||
        name.contains('jaipur') ||
        name.contains('udaipur') ||
        name.contains('jodhpur')) {
      return _rajasthanImage;
    }
    if (name.contains('shimla')) return _shimlaImage;
    if (name.contains('dubai')) return _dubaiImage;
    if (name.contains('maldives') ||
        name.contains('mauritius') ||
        name.contains('seychelles') ||
        name.contains('bora bora') ||
        name.contains('hawaii') ||
        name.contains('andaman')) {
      return _maldivesImage;
    }
    if (name.contains('thailand') ||
        name.contains('phuket') ||
        name.contains('krabi') ||
        name.contains('singapore') ||
        name.contains('malaysia') ||
        name.contains('vietnam')) {
      return _thailandImage;
    }
    return _baliImage;
  }

  IconData _categoryIcon(String label) {
    for (final category in _categories) {
      if (category.label == label) return category.icon;
    }
    return Icons.travel_explore;
  }

  Widget _packageCard(
    HolidayResponsiveUtils responsive,
    _PackageDeal package,
  ) =>
      Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF111827).withValues(alpha: 0.07),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(responsive.scaled(8)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(7),
                child: SizedBox(
                  width: responsive.scaled(responsive.isMobile ? 96 : 132),
                  height: responsive.scaled(responsive.isMobile ? 96 : 118),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(package.imagePath, fit: BoxFit.cover),
                      Positioned(
                        left: 0,
                        top: 0,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: responsive.scaled(5),
                            vertical: responsive.scaled(3),
                          ),
                          decoration: const BoxDecoration(
                            color: HolidayAppTheme.primaryGold,
                            borderRadius: BorderRadius.only(
                              bottomRight: Radius.circular(6),
                            ),
                          ),
                          child: Text(
                            '25% OFF',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: responsive.scaled(8),
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: responsive.scaled(10)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            package.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: const Color(0xFF111827),
                              fontSize: responsive.scaled(13.5),
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        InkResponse(
                          onTap: () => _toggleSavedPackage(package.title),
                          radius: responsive.scaled(18),
                          child: Padding(
                            padding: EdgeInsets.all(responsive.scaled(3)),
                            child: Icon(
                              _savedPackages.contains(package.title)
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: HolidayAppTheme.primaryGold,
                              size: responsive.scaled(18),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: responsive.scaled(3)),
                    Text(
                      package.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: const Color(0xFF6B7280),
                        fontSize: responsive.scaled(10),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: responsive.scaled(7)),
                    Wrap(
                      spacing: responsive.scaled(8),
                      runSpacing: responsive.scaled(5),
                      children: package.inclusions
                          .map(
                            (item) => Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.check_circle,
                                  color: HolidayAppTheme.primaryGold,
                                  size: responsive.scaled(10),
                                ),
                                SizedBox(width: responsive.scaled(3)),
                                Text(
                                  item,
                                  style: TextStyle(
                                    color: const Color(0xFF6B7280),
                                    fontSize: responsive.scaled(8.5),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          )
                          .toList(),
                    ),
                    SizedBox(height: responsive.scaled(7)),
                    Row(
                      children: [
                        Icon(
                          Icons.star,
                          color: const Color(0xFFF59E0B),
                          size: responsive.scaled(12),
                        ),
                        SizedBox(width: responsive.scaled(3)),
                        Expanded(
                          child: Text(
                            package.rating,
                            style: TextStyle(
                              color: const Color(0xFF6B7280),
                              fontSize: responsive.scaled(9.5),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Row(
                              children: [
                                Text(
                                  package.price,
                                  style: TextStyle(
                                    color: HolidayAppTheme.primaryGold,
                                    fontSize: responsive.scaled(13),
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                SizedBox(width: responsive.scaled(5)),
                                Text(
                                  package.oldPrice,
                                  style: TextStyle(
                                    color: const Color(0xFF9CA3AF),
                                    fontSize: responsive.scaled(9),
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: responsive.scaled(5)),
                            SizedBox(
                              height: responsive.scaled(28),
                              child: FilledButton(
                                onPressed: () => _openPackage(package),
                                style: FilledButton.styleFrom(
                                  backgroundColor: HolidayAppTheme.primaryGold,
                                  foregroundColor: Colors.white,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: responsive.scaled(16),
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                ),
                                child: Text(
                                  'Book Now',
                                  style: TextStyle(
                                    fontSize: responsive.scaled(9.5),
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );

  String get _guestSummary {
    final travellers = _adults + _children;
    return '$_rooms Room, $travellers Guest${travellers == 1 ? '' : 's'}';
  }

  Future<void> _pickStartDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? now.add(const Duration(days: 7)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365 * 2)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(
                primary: HolidayAppTheme.primaryGold,
              ),
        ),
        child: child ?? const SizedBox.shrink(),
      ),
    );

    if (picked == null || !mounted) return;
    setState(() => _startDate = picked);
  }

  Future<void> _showCityPicker({
    required String title,
    required String currentValue,
    required ValueChanged<String> onSelected,
  }) async {
    final searchController = TextEditingController();

    final selected = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) {
          final query = searchController.text.trim();
          final suggestions = HolidayLocationService.searchLocations(query);
          final shouldShowSuggestions = query.length >= 2;

          return SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                4,
                16,
                MediaQuery.viewInsetsOf(context).bottom + 16,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * 0.72,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Color(0xFF111827),
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: searchController,
                      autofocus: true,
                      textInputAction: TextInputAction.search,
                      onChanged: (_) => setSheetState(() {}),
                      decoration: InputDecoration(
                        hintText: 'Search city or location',
                        prefixIcon: const Icon(
                          Icons.location_on_outlined,
                          color: Color(0xFF111827),
                        ),
                        isDense: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide:
                              const BorderSide(color: Color(0xFFE5E7EB)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide:
                              const BorderSide(color: Color(0xFFE5E7EB)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: HolidayAppTheme.primaryGold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      !shouldShowSuggestions
                          ? 'Type 2 letters to search quickly'
                          : '${suggestions.length} suggestions',
                      style: const TextStyle(
                        color: Color(0xFF6B7280),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Flexible(
                      child: !shouldShowSuggestions
                          ? const Center(
                              child: Text(
                                'Type at least 2 letters to see location suggestions.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Color(0xFF64748B),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            )
                          : suggestions.isEmpty
                              ? const Center(
                                  child: Text(
                                    'No locations found',
                                    style: TextStyle(
                                      color: Color(0xFF6B7280),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                )
                              : ListView.separated(
                                  shrinkWrap: true,
                                  itemCount: suggestions.length,
                                  separatorBuilder: (_, __) => const Divider(
                                    height: 1,
                                    color: Color(0xFFF1F5F9),
                                  ),
                                  itemBuilder: (context, index) {
                                    final city = suggestions[index];
                                    return ListTile(
                                      contentPadding: EdgeInsets.zero,
                                      leading: Icon(
                                        city == currentValue
                                            ? Icons.radio_button_checked
                                            : Icons.location_on_outlined,
                                        color: city == currentValue
                                            ? HolidayAppTheme.primaryGold
                                            : const Color(0xFF111827),
                                      ),
                                      title: Text(
                                        city,
                                        style: const TextStyle(
                                          color: Color(0xFF111827),
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      onTap: () =>
                                          Navigator.pop(sheetContext, city),
                                    );
                                  },
                                ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    ).whenComplete(searchController.dispose);

    if (selected == null || !mounted) return;
    onSelected(selected);
  }

  Future<void> _showGuestSheet() async {
    var rooms = _rooms;
    var adults = _adults;
    var children = _children;

    final result = await showModalBottomSheet<Map<String, int>>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Room & Guests',
                    style: TextStyle(
                      color: Color(0xFF111827),
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _guestStepperRow(
                    title: 'Rooms',
                    value: rooms,
                    min: 1,
                    max: 6,
                    onChanged: (value) => setSheetState(() => rooms = value),
                  ),
                  _guestStepperRow(
                    title: 'Adults',
                    value: adults,
                    min: 1,
                    max: 12,
                    onChanged: (value) => setSheetState(() => adults = value),
                  ),
                  _guestStepperRow(
                    title: 'Children',
                    value: children,
                    min: 0,
                    max: 8,
                    onChanged: (value) => setSheetState(() => children = value),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: FilledButton(
                      onPressed: () => Navigator.pop(
                        sheetContext,
                        {
                          'rooms': rooms,
                          'adults': adults,
                          'children': children,
                        },
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: HolidayAppTheme.primaryGold,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Apply',
                        style: TextStyle(fontWeight: FontWeight.w900),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );

    if (result == null || !mounted) return;
    setState(() {
      _rooms = result['rooms'] ?? _rooms;
      _adults = result['adults'] ?? _adults;
      _children = result['children'] ?? _children;
    });
  }

  Widget _guestStepperRow({
    required String title,
    required int value,
    required int min,
    required int max,
    required ValueChanged<int> onChanged,
  }) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF111827),
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            IconButton.filled(
              onPressed: value > min ? () => onChanged(value - 1) : null,
              style: IconButton.styleFrom(
                backgroundColor: HolidayAppTheme.primaryGoldSoft,
                foregroundColor: HolidayAppTheme.primaryGold,
                disabledBackgroundColor: const Color(0xFFF3F4F6),
                disabledForegroundColor: const Color(0xFF9CA3AF),
              ),
              icon: const Icon(Icons.remove),
            ),
            SizedBox(
              width: 42,
              child: Text(
                '$value',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF111827),
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            IconButton.filled(
              onPressed: value < max ? () => onChanged(value + 1) : null,
              style: IconButton.styleFrom(
                backgroundColor: HolidayAppTheme.primaryGoldSoft,
                foregroundColor: HolidayAppTheme.primaryGold,
                disabledBackgroundColor: const Color(0xFFF3F4F6),
                disabledForegroundColor: const Color(0xFF9CA3AF),
              ),
              icon: const Icon(Icons.add),
            ),
          ],
        ),
      );

  Future<void> _showOptionSheet({
    required String title,
    required List<String> options,
    required String currentValue,
    required ValueChanged<String> onSelected,
  }) async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF111827),
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              ...options.map(
                (option) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    option == currentValue
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: option == currentValue
                        ? HolidayAppTheme.primaryGold
                        : const Color(0xFF9CA3AF),
                  ),
                  title: Text(
                    option,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  onTap: () => Navigator.pop(sheetContext, option),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (selected == null || !mounted) return;
    onSelected(selected);
  }

  Future<void> _showAllFiltersSheet() async {
    await _showOptionSheet(
      title: 'All Filters',
      options: const ['All Packages', 'Family', 'Honeymoon', 'Adventure'],
      currentValue: 'All Packages',
      onSelected: (value) => _showInfo('$value filter applied.'),
    );
  }

  void _searchHolidayPackages() {
    if (_startingFrom.trim().isEmpty || _travellingTo.trim().isEmpty) {
      _showInfo('Please select starting and travelling locations.');
      return;
    }

    final when = _startDate == null
        ? 'any date'
        : DateFormat('dd MMM').format(_startDate!);
    _showInfo(
        'Searching $_travellingTo packages from $_startingFrom for $when.');
    _openAllPackages();
  }

  void _openDestinationPackage(String destination) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HolidayPackageDetailsScreen(
          title: '$destination Delight',
          duration: '5N / 6D | Flight + Hotel + Transfer',
          imagePath: _imageForDestination(destination),
          price: _priceForDestination(destination),
          oldPrice: 'Rs 60,999',
          rating: '4.8 (365)',
          inclusions: const [
            'Breakfast',
            'Sightseeing',
            'Private Transfer',
          ],
        ),
      ),
    );
  }

  void _openPackage(_PackageDeal package) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HolidayPackageDetailsScreen(
          title: package.title,
          duration: package.subtitle,
          imagePath: package.imagePath,
          price: _priceToInt(package.price),
          oldPrice: package.oldPrice,
          rating: package.rating,
          inclusions: package.inclusions,
        ),
      ),
    );
  }

  void _openAllPackages({String title = 'Holiday Packages'}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HolidayPackagesScreen(title: title),
      ),
    );
  }

  void _toggleSavedDestination(String destination) {
    setState(() {
      if (!_savedDestinations.add(destination)) {
        _savedDestinations.remove(destination);
      }
    });
  }

  void _toggleSavedPackage(String packageTitle) {
    setState(() {
      if (!_savedPackages.add(packageTitle)) {
        _savedPackages.remove(packageTitle);
      }
    });
  }

  Future<void> _showSavedDestinations() async {
    final responsive = HolidayResponsiveUtils.of(context);
    final destinations = _savedDestinations.toList()..sort();

    if (destinations.isEmpty) {
      _showInfo('Tap any destination heart to save it here.');
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) {
          final savedDestinations = _savedDestinations.toList()..sort();

          return SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                responsive.horizontalPadding,
                0,
                responsive.horizontalPadding,
                responsive.scaled(18),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: responsive.scaled(30),
                        height: responsive.scaled(30),
                        decoration: const BoxDecoration(
                          color: HolidayAppTheme.primaryGoldSoft,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.favorite,
                          color: HolidayAppTheme.primaryGold,
                          size: responsive.scaled(16),
                        ),
                      ),
                      SizedBox(width: responsive.scaled(9)),
                      Expanded(
                        child: Text(
                          'Saved Destinations',
                          style: TextStyle(
                            color: const Color(0xFF111827),
                            fontSize: responsive.scaled(18),
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: responsive.scaled(12)),
                  if (savedDestinations.isEmpty)
                    Text(
                      'No saved destinations yet.',
                      style: TextStyle(
                        color: const Color(0xFF6B7280),
                        fontSize: responsive.scaled(12),
                        fontWeight: FontWeight.w700,
                      ),
                    )
                  else
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.sizeOf(context).height * 0.55,
                      ),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: savedDestinations.length,
                        separatorBuilder: (_, __) =>
                            SizedBox(height: responsive.scaled(8)),
                        itemBuilder: (context, index) {
                          final destination = savedDestinations[index];
                          return _categoryDestinationTile(
                            responsive,
                            destination: destination,
                            groupTitle: 'Saved',
                            onTap: () {
                              Navigator.pop(sheetContext);
                              _openDestinationPackage(destination);
                            },
                            onFavoriteTap: () {
                              _toggleSavedDestination(destination);
                              setSheetState(() {});
                            },
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  int _priceToInt(String price) {
    final digits = price.replaceAll(RegExp('[^0-9]'), '');
    return int.tryParse(digits) ?? 0;
  }

  int _priceForDestination(String destination) {
    final name = destination.toLowerCase();
    if (name.contains('maldives') ||
        name.contains('mauritius') ||
        name.contains('seychelles')) {
      return 55999;
    }
    if (name.contains('dubai')) return 49999;
    if (name.contains('thailand') ||
        name.contains('phuket') ||
        name.contains('krabi')) {
      return 22999;
    }
    if (name.contains('kashmir') ||
        name.contains('manali') ||
        name.contains('shimla')) {
      return 18999;
    }
    if (name.contains('goa') ||
        name.contains('alibaug') ||
        name.contains('pondicherry')) {
      return 12999;
    }
    return 45999;
  }

  String _formatIndianPrice(int value) {
    final digits = value.toString();
    if (digits.length <= 3) return digits;
    final lastThree = digits.substring(digits.length - 3);
    final prefix = digits.substring(0, digits.length - 3);
    final groupedPrefix = prefix.replaceAllMapped(
      RegExp(r'\B(?=(\d{2})+(?!\d))'),
      (_) => ',',
    );
    return '$groupedPrefix,$lastThree';
  }

  void _showInfo(String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 2),
        ),
      );
  }
}

class _HolidayDestinationListScreen extends StatefulWidget {
  const _HolidayDestinationListScreen({
    required this.title,
    required this.initialCategory,
    required this.groups,
    required this.savedDestinations,
    required this.imageForDestination,
    required this.priceForDestination,
    required this.formatIndianPrice,
    required this.onFavoriteChanged,
  });

  final String title;
  final String initialCategory;
  final List<_CategoryDestinationGroup> groups;
  final Set<String> savedDestinations;
  final String Function(String destination) imageForDestination;
  final int Function(String destination) priceForDestination;
  final String Function(int value) formatIndianPrice;
  final ValueChanged<String> onFavoriteChanged;

  @override
  State<_HolidayDestinationListScreen> createState() =>
      _HolidayDestinationListScreenState();
}

class _HolidayDestinationListScreenState
    extends State<_HolidayDestinationListScreen> {
  late String _selectedCategory = widget.initialCategory;
  bool _isSearching = false;
  String? _selectedRegion;
  final TextEditingController _searchController = TextEditingController();

  static const List<String> _categoryTabs = [
    'Beach',
    'International',
    'Honeymoon',
    'Family',
    'Weekend',
    'Budget Trips',
    'Visa-Free Countries',
    'Top Trending Packages',
  ];

  List<_CategoryDestinationGroup> get _activeGroups {
    final categoryGroups =
        _HolidayHomeScreenState._categoryDestinations[_selectedCategory];
    if (categoryGroups != null) return categoryGroups;

    switch (_selectedCategory) {
      case 'Budget Trips':
        return [
          _CategoryDestinationGroup(
            'Budget Trips',
            _HolidayHomeScreenState._budgetTrips
                .map((destination) => destination.name)
                .toList(),
          ),
        ];
      case 'Visa-Free Countries':
        return [
          _CategoryDestinationGroup(
            'Visa-Free Countries',
            _HolidayHomeScreenState._visaFreeCountries
                .map((destination) => destination.name)
                .toList(),
          ),
        ];
      case 'Top Trending Packages':
        return [
          _CategoryDestinationGroup(
            'Top Trending Packages',
            _HolidayHomeScreenState._packages
                .map((package) => package.title.split(' ').first)
                .toList(),
          ),
        ];
      default:
        return widget.groups;
    }
  }

  List<_DestinationListEntry> get _destinations {
    final values = <String, _DestinationListEntry>{};
    for (final group in _activeGroups) {
      for (final destination in group.destinations) {
        values[destination] = _DestinationListEntry(destination, group.title);
      }
    }
    return values.values.toList();
  }

  List<_DestinationListEntry> get _visibleDestinations {
    final query = _searchController.text.trim().toLowerCase();
    final region = _selectedRegion;
    final regionDestinations = region == null
        ? _destinations
        : _destinations
            .where((entry) => _entryMatchesRegion(entry, region))
            .toList();

    if (query.isEmpty) return regionDestinations;

    return regionDestinations
        .where(
          (entry) =>
              entry.destination.toLowerCase().contains(query) ||
              entry.groupTitle.toLowerCase().contains(query),
        )
        .toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final responsive = HolidayResponsiveUtils.of(context);
    final maxWidth = responsive.isDesktop
        ? 760.0
        : responsive.isTablet
            ? 640.0
            : double.infinity;
    final visibleDestinations = _visibleDestinations;

    return Scaffold(
      backgroundColor: HolidayAppTheme.pageBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF111827),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: !_isSearching,
        leading: IconButton(
          visualDensity: VisualDensity.compact,
          onPressed: () => Navigator.maybePop(context),
          icon: Icon(Icons.arrow_back, size: responsive.scaled(20)),
        ),
        titleSpacing: _isSearching ? 0 : null,
        title: _isSearching
            ? SizedBox(
                height: responsive.scaled(38),
                child: TextField(
                  controller: _searchController,
                  autofocus: true,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search locations',
                    isDense: true,
                    prefixIcon: Icon(Icons.search, size: responsive.scaled(18)),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: responsive.scaled(10),
                      vertical: responsive.scaled(9),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: HolidayAppTheme.primaryGold,
                      ),
                    ),
                  ),
                ),
              )
            : Text(
                widget.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize:
                      responsive.scaled(responsive.isSmallPhone ? 14 : 16),
                  fontWeight: FontWeight.w900,
                ),
              ),
        actions: [
          IconButton(
            visualDensity: VisualDensity.compact,
            constraints: BoxConstraints.tightFor(
              width: responsive.scaled(40),
              height: responsive.scaled(40),
            ),
            padding: EdgeInsets.zero,
            tooltip: _isSearching ? 'Close search' : 'Search locations',
            onPressed: () {
              setState(() {
                if (_isSearching) {
                  _searchController.clear();
                }
                _isSearching = !_isSearching;
              });
            },
            icon: Icon(
              _isSearching ? Icons.close : Icons.search,
              size: responsive.scaled(20),
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Filter locations',
            icon: Icon(Icons.tune, size: responsive.scaled(20)),
            onSelected: (region) {
              setState(() => _selectedRegion = region);
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'India', child: Text('India')),
              PopupMenuItem(
                value: 'International',
                child: Text('International'),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: _categoryTabsBar(responsive)),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    responsive.horizontalPadding,
                    responsive.scaled(10),
                    responsive.horizontalPadding,
                    responsive.scaled(18),
                  ),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        if (visibleDestinations.isEmpty) {
                          return _emptyState(responsive);
                        }

                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: responsive.scaled(10),
                          ),
                          child: _destinationCard(
                            responsive,
                            visibleDestinations[index],
                          ),
                        );
                      },
                      childCount: visibleDestinations.isEmpty
                          ? 1
                          : visibleDestinations.length,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool _entryMatchesRegion(_DestinationListEntry entry, String region) {
    final groupTitle = entry.groupTitle.toLowerCase();
    if (region == 'India') {
      return groupTitle == 'india' || groupTitle.startsWith('from ');
    }
    return groupTitle == 'international' || groupTitle == 'popular countries';
  }

  Widget _categoryTabsBar(HolidayResponsiveUtils responsive) => Container(
        width: double.infinity,
        margin: EdgeInsets.fromLTRB(
          responsive.horizontalPadding,
          responsive.scaled(8),
          responsive.horizontalPadding,
          responsive.scaled(9),
        ),
        padding: EdgeInsets.symmetric(
          horizontal: responsive.scaled(8),
          vertical: responsive.scaled(8),
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFF1F5F9)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF111827).withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final columns = responsive.isMobile ? 4 : 5;
            final gap = responsive.scaled(7);
            final itemWidth =
                (constraints.maxWidth - (gap * (columns - 1))) / columns;

            return Wrap(
              spacing: gap,
              runSpacing: responsive.scaled(8),
              children: List.generate(_categoryTabs.length, (index) {
                final category = _categoryTabs[index];
                final isSelected = category == _selectedCategory;

                return InkWell(
                  onTap: () {
                    setState(() {
                      _selectedCategory = category;
                      _selectedRegion = null;
                      _searchController.clear();
                      _isSearching = false;
                    });
                  },
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    width: itemWidth,
                    height: responsive.scaled(68),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: responsive.scaled(31),
                          height: responsive.scaled(31),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? HolidayAppTheme.primaryGold
                                : HolidayAppTheme.primaryGoldSoft,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _categoryIcon(category),
                            color: isSelected
                                ? Colors.white
                                : HolidayAppTheme.primaryGold,
                            size: responsive.scaled(16),
                          ),
                        ),
                        SizedBox(height: responsive.scaled(4)),
                        Text(
                          category,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: const Color(0xFF111827),
                            fontSize: responsive.scaled(8.8),
                            fontWeight:
                                isSelected ? FontWeight.w900 : FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            );
          },
        ),
      );

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Beach':
        return Icons.beach_access_outlined;
      case 'International':
        return Icons.public_outlined;
      case 'Honeymoon':
        return Icons.favorite_border;
      case 'Family':
        return Icons.family_restroom_outlined;
      case 'Weekend':
        return Icons.weekend_outlined;
      case 'Budget Trips':
        return Icons.savings_outlined;
      case 'Visa-Free Countries':
        return Icons.no_accounts_outlined;
      case 'Top Trending Packages':
        return Icons.trending_up_rounded;
      default:
        return Icons.travel_explore;
    }
  }

  Widget _emptyState(HolidayResponsiveUtils responsive) => Padding(
        padding: EdgeInsets.symmetric(vertical: responsive.scaled(42)),
        child: Column(
          children: [
            Icon(
              Icons.travel_explore,
              color: HolidayAppTheme.primaryGold,
              size: responsive.scaled(38),
            ),
            SizedBox(height: responsive.scaled(10)),
            Text(
              'No destinations found',
              style: TextStyle(
                color: const Color(0xFF111827),
                fontSize: responsive.scaled(14),
                fontWeight: FontWeight.w900,
              ),
            ),
            SizedBox(height: responsive.scaled(4)),
            Text(
              'Try another category or search.',
              style: TextStyle(
                color: const Color(0xFF6B7280),
                fontSize: responsive.scaled(11),
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );

  Widget _destinationCard(
    HolidayResponsiveUtils responsive,
    _DestinationListEntry entry,
  ) {
    final destination = entry.destination;
    final price = widget.priceForDestination(destination);
    final oldPrice = (price * 1.32).round();
    final discount = (100 - (price / oldPrice * 100)).round();
    final isSaved = widget.savedDestinations.contains(destination);

    return InkWell(
      onTap: () => _openDestinationPackage(destination),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: EdgeInsets.all(responsive.scaled(8)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFF1F5F9)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF111827).withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(7),
              child: Image.asset(
                widget.imageForDestination(destination),
                width: responsive.scaled(responsive.isMobile ? 86 : 116),
                height: responsive.scaled(responsive.isMobile ? 102 : 120),
                fit: BoxFit.cover,
              ),
            ),
            SizedBox(width: responsive.scaled(10)),
            Expanded(
              child: SizedBox(
                height: responsive.scaled(responsive.isMobile ? 102 : 120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            destination,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: const Color(0xFF111827),
                              fontSize: responsive.scaled(12.5),
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        InkResponse(
                          onTap: () {
                            widget.onFavoriteChanged(destination);
                            setState(() {});
                          },
                          radius: responsive.scaled(18),
                          child: Padding(
                            padding: EdgeInsets.all(responsive.scaled(3)),
                            child: Icon(
                              isSaved ? Icons.favorite : Icons.favorite_border,
                              color: isSaved
                                  ? HolidayAppTheme.primaryGold
                                  : const Color(0xFFCBD5E1),
                              size: responsive.scaled(19),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: responsive.scaled(3)),
                    Row(
                      children: [
                        Icon(
                          Icons.star,
                          color: const Color(0xFFF59E0B),
                          size: responsive.scaled(12),
                        ),
                        SizedBox(width: responsive.scaled(3)),
                        Expanded(
                          child: Text(
                            '4.8 (365) | ${entry.groupTitle}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: const Color(0xFF6B7280),
                              fontSize: responsive.scaled(9.5),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: responsive.scaled(6),
                      runSpacing: responsive.scaled(2),
                      children: [
                        Text(
                          'Rs ${widget.formatIndianPrice(price)}',
                          style: TextStyle(
                            color: HolidayAppTheme.primaryGold,
                            fontSize: responsive.scaled(13.5),
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          'Rs ${widget.formatIndianPrice(oldPrice)}',
                          style: TextStyle(
                            color: const Color(0xFF9CA3AF),
                            fontSize: responsive.scaled(9),
                            decoration: TextDecoration.lineThrough,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '$discount% OFF',
                          style: TextStyle(
                            color: HolidayAppTheme.primaryGold,
                            fontSize: responsive.scaled(8.5),
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Icon(
                        Icons.chevron_right,
                        color: const Color(0xFFCBD5E1),
                        size: responsive.scaled(20),
                      ),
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

  void _openDestinationPackage(String destination) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HolidayPackageDetailsScreen(
          title: '$destination Delight',
          duration: '5N / 6D | Flight + Hotel + Transfer',
          imagePath: widget.imageForDestination(destination),
          price: widget.priceForDestination(destination),
          oldPrice: 'Rs 60,999',
          rating: '4.8 (365)',
          inclusions: const [
            'Breakfast',
            'Sightseeing',
            'Private Transfer',
          ],
        ),
      ),
    );
  }
}

class _DestinationListEntry {
  const _DestinationListEntry(this.destination, this.groupTitle);

  final String destination;
  final String groupTitle;
}

class _HeroCheck extends StatelessWidget {
  const _HeroCheck(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.verified, color: Colors.white, size: 11),
        const SizedBox(width: 3),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 8.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _HolidayCategory {
  const _HolidayCategory(this.label, this.icon);

  final String label;
  final IconData icon;
}

class _CategoryDestinationGroup {
  const _CategoryDestinationGroup(this.title, this.destinations);

  final String title;
  final List<String> destinations;
}

class _Destination {
  const _Destination(this.name, this.price, this.imagePath);

  final String name;
  final String price;
  final String imagePath;
}

class _PackageDeal {
  const _PackageDeal({
    required this.title,
    required this.subtitle,
    required this.inclusions,
    required this.rating,
    required this.price,
    required this.oldPrice,
    required this.imagePath,
  });

  final String title;
  final String subtitle;
  final List<String> inclusions;
  final String rating;
  final String price;
  final String oldPrice;
  final String imagePath;
}
