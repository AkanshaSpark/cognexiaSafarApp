import 'package:flutter/material.dart';

import 'package:cognexiai_safar/features/holiday/screens/holiday_package_details_screen.dart';
import 'package:cognexiai_safar/features/holiday/theme/holiday_app_theme.dart';
import 'package:cognexiai_safar/features/holiday/utils/holiday_responsive_utils.dart';

class HolidayPackagesScreen extends StatefulWidget {
  const HolidayPackagesScreen({
    super.key,
    this.title = 'Holiday Packages',
  });

  final String title;

  @override
  State<HolidayPackagesScreen> createState() => _HolidayPackagesScreenState();
}

class _HolidayPackagesScreenState extends State<HolidayPackagesScreen> {
  int _selectedCategoryIndex = 0;
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _savedPackages = <String>{};
  final Set<String> _savedDestinations = <String>{};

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

  static const List<String> _categories = [
    'Beach',
    'International',
    'Honeymoon',
    'Family',
    'Weekend',
    'Budget Trips',
    'Visa-Free Countries',
    'Top Trending Packages',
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
        'Dubai Beach Resorts',
        'Sri Lanka Beaches',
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

  static const List<_HolidayPackageItem> _packages = [
    _HolidayPackageItem(
      title: 'Bali Delight',
      subtitle: '5N / 6D | Flight + Hotel + Transfer',
      rating: '4.8 (365)',
      price: 'Rs 45,999',
      oldPrice: 'Rs 60,999',
      discount: '24% OFF',
      imagePath: _baliImage,
      categories: [
        'Beach',
        'International',
        'Honeymoon',
        'Weekend',
        'Visa-Free Countries',
        'Top Trending Packages',
      ],
      inclusions: ['Breakfast', 'Sightseeing', 'Private Transfer'],
    ),
    _HolidayPackageItem(
      title: 'Maldives Getaway',
      subtitle: '4N / 5D | All Inclusive',
      rating: '4.7 (248)',
      price: 'Rs 55,999',
      oldPrice: 'Rs 74,000',
      discount: '24% OFF',
      imagePath: _maldivesImage,
      categories: [
        'Beach',
        'International',
        'Honeymoon',
        'Visa-Free Countries',
        'Top Trending Packages',
      ],
      inclusions: ['All Meals', 'Water Sports', 'Resort Stay'],
    ),
    _HolidayPackageItem(
      title: 'Dubai Explorer',
      subtitle: '5N / 6D | Flight + Hotel + Visa',
      rating: '4.5 (197)',
      price: 'Rs 49,999',
      oldPrice: 'Rs 65,999',
      discount: '24% OFF',
      imagePath: _dubaiImage,
      categories: [
        'International',
        'Family',
        'Weekend',
        'Visa-Free Countries',
        'Top Trending Packages',
      ],
      inclusions: ['Breakfast', 'City Tour', 'Desert Safari'],
    ),
    _HolidayPackageItem(
      title: 'Thailand Special',
      subtitle: '4N / 5D | Flight + Hotel + Transfer',
      rating: '4.4 (112)',
      price: 'Rs 22,999',
      oldPrice: 'Rs 30,000',
      discount: '23% OFF',
      imagePath: _thailandImage,
      categories: [
        'Beach',
        'International',
        'Family',
        'Weekend',
        'Budget Trips',
        'Visa-Free Countries',
      ],
      inclusions: ['Breakfast', 'Island Tour', 'Shared Transfer'],
    ),
    _HolidayPackageItem(
      title: 'Europe Highlights',
      subtitle: '7N / 8D | Breakfast + Visa',
      rating: '4.8 (201)',
      price: 'Rs 1,15,999',
      oldPrice: 'Rs 1,50,000',
      discount: '23% OFF',
      imagePath: _baliImage,
      categories: [
        'International',
        'Family',
        'Honeymoon',
        'Top Trending Packages',
      ],
      inclusions: ['Breakfast', 'Guided Tours', 'Visa Assistance'],
    ),
  ];

  List<_HolidayPackageItem> get _visiblePackages {
    final selected = _categories[_selectedCategoryIndex];
    final query = _searchController.text.trim().toLowerCase();
    final categoryPackages = _packages
        .where((package) => package.categories.contains(selected))
        .toList();

    if (query.isEmpty) return categoryPackages;

    return categoryPackages
        .where(
          (package) =>
              package.title.toLowerCase().contains(query) ||
              package.subtitle.toLowerCase().contains(query) ||
              package.categories.any(
                (category) => category.toLowerCase().contains(query),
              ),
        )
        .toList();
  }

  @override
  void initState() {
    super.initState();
    final titleIndex = _categories.indexOf(widget.title);
    if (titleIndex != -1) {
      _selectedCategoryIndex = titleIndex;
    }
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
    final visiblePackages = _visiblePackages;

    return Scaffold(
      backgroundColor: HolidayAppTheme.pageBackground,
      appBar: _appBar(responsive),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: _categoryTabs(responsive)),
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
                        if (visiblePackages.isEmpty) {
                          return _emptyState(responsive);
                        }

                        if (index == visiblePackages.length) {
                          return _customizeBanner(responsive);
                        }

                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: responsive.scaled(10),
                          ),
                          child: _packageCard(
                            responsive,
                            visiblePackages[index],
                          ),
                        );
                      },
                      childCount: visiblePackages.isEmpty
                          ? 1
                          : visiblePackages.length + 1,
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

  PreferredSizeWidget _appBar(HolidayResponsiveUtils responsive) => AppBar(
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
                  textInputAction: TextInputAction.search,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search packages',
                    isDense: true,
                    prefixIcon: Icon(
                      Icons.search,
                      size: responsive.scaled(18),
                    ),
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
            tooltip: _isSearching ? 'Close search' : 'Search packages',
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
            onSelected: _showFilterDestinations,
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'India', child: Text('India')),
              PopupMenuItem(
                value: 'International',
                child: Text('International'),
              ),
            ],
          ),
        ],
      );

  Widget _categoryTabs(HolidayResponsiveUtils responsive) => ColoredBox(
        color: HolidayAppTheme.pageBackground,
        child: Container(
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
              final columns = responsive.isMobile ? 4 : 6;
              final gap = responsive.scaled(7);
              final itemWidth =
                  (constraints.maxWidth - (gap * (columns - 1))) / columns;

              return Wrap(
                spacing: gap,
                runSpacing: responsive.scaled(8),
                children: List.generate(_categories.length, (index) {
                  final label = _categories[index];
                  final isSelected = index == _selectedCategoryIndex;
                  return InkWell(
                    onTap: () => _selectCategory(index),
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
                              _categoryIcon(label),
                              color: isSelected
                                  ? Colors.white
                                  : HolidayAppTheme.primaryGold,
                              size: responsive.scaled(16),
                            ),
                          ),
                          SizedBox(height: responsive.scaled(4)),
                          Text(
                            label,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: const Color(0xFF111827),
                              fontSize: responsive.scaled(8.8),
                              fontWeight: isSelected
                                  ? FontWeight.w900
                                  : FontWeight.w700,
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
        ),
      );

  Widget _emptyState(HolidayResponsiveUtils responsive) => Padding(
        padding: EdgeInsets.symmetric(vertical: responsive.scaled(42)),
        child: Column(
          children: [
            Icon(
              Icons.card_travel,
              color: HolidayAppTheme.primaryGold,
              size: responsive.scaled(38),
            ),
            SizedBox(height: responsive.scaled(10)),
            Text(
              'No packages found',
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

  Widget _packageCard(
    HolidayResponsiveUtils responsive,
    _HolidayPackageItem package,
  ) {
    final imageWidth = responsive.scaled(responsive.isSmallPhone
        ? 82
        : responsive.isMobile
            ? 90
            : 116);
    final imageHeight = responsive.scaled(responsive.isSmallPhone
        ? 116
        : responsive.isMobile
            ? 110
            : 120);

    return InkWell(
        onTap: () => _openPackage(package),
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
                  package.imagePath,
                  width: imageWidth,
                  height: imageHeight,
                  fit: BoxFit.cover,
                ),
              ),
              SizedBox(width: responsive.scaled(10)),
              Expanded(
                child: SizedBox(
                  height: imageHeight,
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
                                fontSize: responsive.scaled(12.5),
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
                                color: _savedPackages.contains(package.title)
                                    ? HolidayAppTheme.primaryGold
                                    : const Color(0xFFCBD5E1),
                                size: responsive.scaled(19),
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
                          fontSize: responsive.scaled(9.5),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.star,
                                      color: const Color(0xFFF59E0B),
                                      size: responsive.scaled(12),
                                    ),
                                    SizedBox(width: responsive.scaled(3)),
                                    Text(
                                      package.rating,
                                      style: TextStyle(
                                        color: const Color(0xFF6B7280),
                                        fontSize: responsive.scaled(9.5),
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: responsive.scaled(7)),
                                Wrap(
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: responsive.scaled(6),
                                  runSpacing: responsive.scaled(2),
                                  children: [
                                    Text(
                                      package.price,
                                      style: TextStyle(
                                        color: HolidayAppTheme.primaryGold,
                                        fontSize: responsive.scaled(13.5),
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    Text(
                                      package.oldPrice,
                                      style: TextStyle(
                                        color: const Color(0xFF9CA3AF),
                                        fontSize: responsive.scaled(9),
                                        decoration: TextDecoration.lineThrough,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      package.discount,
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
                          Icon(
                            Icons.chevron_right,
                            color: const Color(0xFFCBD5E1),
                            size: responsive.scaled(20),
                          ),
                        ],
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

  Widget _customizeBanner(HolidayResponsiveUtils responsive) => Container(
        padding: EdgeInsets.all(responsive.scaled(13)),
        decoration: BoxDecoration(
          color: const Color(0xFFFFE7E9),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Customize Your Holiday',
                    style: TextStyle(
                      color: const Color(0xFF111827),
                      fontSize: responsive.scaled(13),
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: responsive.scaled(4)),
                  Text(
                    'Plan your perfect trip with us',
                    style: TextStyle(
                      color: const Color(0xFF6B7280),
                      fontSize: responsive.scaled(10),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: responsive.scaled(10)),
                  SizedBox(
                    height: responsive.scaled(30),
                    child: FilledButton(
                      onPressed: () =>
                          _showInfo('Holiday expert request sent.'),
                      style: FilledButton.styleFrom(
                        backgroundColor: HolidayAppTheme.primaryGold,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(
                          horizontal: responsive.scaled(14),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                      child: Text(
                        'Plan Now',
                        style: TextStyle(
                          fontSize: responsive.scaled(9.5),
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: responsive.scaled(8)),
            Icon(
              Icons.travel_explore,
              color: HolidayAppTheme.primaryGold,
              size: responsive.scaled(58),
            ),
          ],
        ),
      );

  void _selectCategory(int index) {
    setState(() {
      _selectedCategoryIndex = index;
      _searchController.clear();
      _isSearching = false;
    });
  }

  void _openCategoryDestinationsPage(
    List<_CategoryDestinationGroup> groups,
  ) {
    final destinations = <_PackageDestinationEntry>[];
    final added = <String>{};

    for (final group in groups) {
      for (final destination in group.destinations) {
        if (added.add(destination)) {
          destinations.add(_PackageDestinationEntry(destination, group.title));
        }
      }
    }

    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => _HolidayPackageDestinationListScreen(
          destinations: destinations,
          savedDestinations: _savedDestinations,
          imageForDestination: _imageForDestination,
          priceForDestination: _priceForDestination,
          formatIndianPrice: _formatIndianPrice,
          onFavoriteChanged: _toggleSavedDestination,
        ),
      ),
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
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) => SafeArea(
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: responsive.isMobile ? 0.92 : 0.82,
          minChildSize: responsive.isMobile ? 0.72 : 0.62,
          maxChildSize: 0.96,
          builder: (context, controller) {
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
                      width: responsive.scaled(24),
                      height: responsive.scaled(24),
                      decoration: const BoxDecoration(
                        color: HolidayAppTheme.primaryGoldSoft,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _categoryIcon(title),
                        color: HolidayAppTheme.primaryGold,
                        size: responsive.scaled(13),
                      ),
                    ),
                    SizedBox(width: responsive.scaled(8)),
                    Expanded(
                      child: Text(
                        '$title Destinations',
                        style: TextStyle(
                          color: const Color(0xFF111827),
                          fontSize: responsive.scaled(14),
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: () => Navigator.pop(sheetContext),
                      icon: Icon(
                        Icons.close,
                        size: responsive.scaled(17),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: responsive.scaled(6)),
                ...groups.expand(
                  (group) => group.destinations.map(
                    (destination) => Padding(
                      padding: EdgeInsets.only(
                        bottom: responsive.scaled(6),
                      ),
                      child: _categoryDestinationTile(
                        responsive,
                        destination: destination,
                        groupTitle: group.title,
                        onTap: () {
                          Navigator.pop(sheetContext);
                          _openDestinationPackage(destination);
                        },
                      ),
                    ),
                  ),
                ),
              ],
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
      borderRadius: BorderRadius.circular(7),
      child: Container(
        padding: EdgeInsets.all(responsive.scaled(6)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: const Color(0xFFF1F5F9)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF111827).withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.asset(
                _imageForDestination(destination),
                width: responsive.scaled(58),
                height: responsive.scaled(64),
                fit: BoxFit.cover,
              ),
            ),
            SizedBox(width: responsive.scaled(8)),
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
                      fontSize: responsive.scaled(11),
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: responsive.scaled(2)),
                  Row(
                    children: [
                      Icon(
                        Icons.star,
                        color: const Color(0xFFF59E0B),
                        size: responsive.scaled(10),
                      ),
                      SizedBox(width: responsive.scaled(3)),
                      Expanded(
                        child: Text(
                          '4.8 (365) | $groupTitle',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: const Color(0xFF6B7280),
                            fontSize: responsive.scaled(8.8),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: responsive.scaled(4)),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: responsive.scaled(5),
                    runSpacing: responsive.scaled(2),
                    children: [
                      Text(
                        'Rs ${_formatIndianPrice(price)}',
                        style: TextStyle(
                          color: HolidayAppTheme.primaryGold,
                          fontSize: responsive.scaled(10.5),
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        'Rs ${_formatIndianPrice(oldPrice)}',
                        style: TextStyle(
                          color: const Color(0xFF9CA3AF),
                          fontSize: responsive.scaled(8),
                          decoration: TextDecoration.lineThrough,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '$discount% OFF',
                        style: TextStyle(
                          color: HolidayAppTheme.primaryGold,
                          fontSize: responsive.scaled(8),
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
                      size: responsive.scaled(17),
                    ),
                  ),
                ),
                SizedBox(height: responsive.scaled(22)),
                Icon(
                  Icons.chevron_right_rounded,
                  color: const Color(0xFFCBD5E1),
                  size: responsive.scaled(17),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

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
    switch (label) {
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

  void _openPackage(_HolidayPackageItem package) {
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

  void _toggleSavedPackage(String packageTitle) {
    setState(() {
      if (!_savedPackages.add(packageTitle)) {
        _savedPackages.remove(packageTitle);
      }
    });
  }

  void _toggleSavedDestination(String destination) {
    setState(() {
      if (!_savedDestinations.add(destination)) {
        _savedDestinations.remove(destination);
      }
    });
  }

  Future<void> _showFilterDestinations(String region) async {
    final destinations = _destinationsForRegion(region)
        .map((destination) => _PackageDestinationEntry(destination, region))
        .toList();

    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => _HolidayPackageDestinationListScreen(
          destinations: destinations,
          savedDestinations: _savedDestinations,
          imageForDestination: _imageForDestination,
          priceForDestination: _priceForDestination,
          formatIndianPrice: _formatIndianPrice,
          onFavoriteChanged: _toggleSavedDestination,
        ),
      ),
    );
  }

  List<String> _destinationsForRegion(String region) {
    final normalizedRegion = region.toLowerCase();
    final values = <String>{};

    for (final groups in _categoryDestinations.values) {
      for (final group in groups) {
        final title = group.title.toLowerCase();
        final isIndia = normalizedRegion == 'india' && title == 'india';
        final isInternational = normalizedRegion == 'international' &&
            (title == 'international' || title == 'popular countries');

        if (isIndia || isInternational) {
          values.addAll(group.destinations);
        }
      }
    }

    return values.toList()..sort();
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

class _HolidayPackageDestinationListScreen extends StatefulWidget {
  const _HolidayPackageDestinationListScreen({
    required this.destinations,
    required this.savedDestinations,
    required this.imageForDestination,
    required this.priceForDestination,
    required this.formatIndianPrice,
    required this.onFavoriteChanged,
  });

  final List<_PackageDestinationEntry> destinations;
  final Set<String> savedDestinations;
  final String Function(String destination) imageForDestination;
  final int Function(String destination) priceForDestination;
  final String Function(int value) formatIndianPrice;
  final ValueChanged<String> onFavoriteChanged;

  @override
  State<_HolidayPackageDestinationListScreen> createState() =>
      _HolidayPackageDestinationListScreenState();
}

class _HolidayPackageDestinationListScreenState
    extends State<_HolidayPackageDestinationListScreen> {
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  List<_PackageDestinationEntry> get _visibleDestinations {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return widget.destinations;

    return widget.destinations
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
                'Holiday Packages',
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
            constraints: BoxConstraints(
              maxWidth: responsive.scaled(responsive.isMobile ? 260 : 320),
            ),
            icon: Icon(Icons.tune, size: responsive.scaled(20)),
            onSelected: _openDestinationPackage,
            itemBuilder: (context) => _destinationFilterItems(responsive),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    responsive.horizontalPadding,
                    responsive.scaled(10),
                    responsive.horizontalPadding,
                    responsive.scaled(18),
                  ),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => Padding(
                        padding: EdgeInsets.only(bottom: responsive.scaled(10)),
                        child: _destinationCard(
                          responsive,
                          visibleDestinations[index],
                        ),
                      ),
                      childCount: visibleDestinations.length,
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

  List<PopupMenuEntry<String>> _destinationFilterItems(
    HolidayResponsiveUtils responsive,
  ) {
    final byRegion = <String, List<String>>{};
    for (final entry in widget.destinations) {
      byRegion.putIfAbsent(entry.groupTitle, () => <String>[]).add(
            entry.destination,
          );
    }

    final items = <PopupMenuEntry<String>>[];
    for (final region in byRegion.keys) {
      if (items.isNotEmpty) items.add(const PopupMenuDivider());
      items.add(
        PopupMenuItem<String>(
          enabled: false,
          height: responsive.scaled(30),
          child: Text(
            region,
            style: TextStyle(
              color: HolidayAppTheme.primaryGold,
              fontSize: responsive.scaled(11),
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      );
      for (final destination in byRegion[region]!) {
        items.add(
          PopupMenuItem<String>(
            value: destination,
            height: responsive.scaled(34),
            child: Text(
              destination,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: const Color(0xFF111827),
                fontSize: responsive.scaled(12),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        );
      }
    }
    return items;
  }

  Widget _destinationCard(
    HolidayResponsiveUtils responsive,
    _PackageDestinationEntry entry,
  ) {
    final destination = entry.destination;
    final price = widget.priceForDestination(destination);
    final oldPrice = (price * 1.32).round();
    final discount = (100 - (price / oldPrice * 100)).round();
    final isSaved = widget.savedDestinations.contains(destination);
    final imageWidth = responsive.scaled(responsive.isSmallPhone
        ? 82
        : responsive.isMobile
            ? 90
            : 116);
    final imageHeight = responsive.scaled(responsive.isSmallPhone
        ? 116
        : responsive.isMobile
            ? 110
            : 120);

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
                width: imageWidth,
                height: imageHeight,
                fit: BoxFit.cover,
              ),
            ),
            SizedBox(width: responsive.scaled(10)),
            Expanded(
              child: SizedBox(
                height: imageHeight,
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

class _HolidayPackageItem {
  const _HolidayPackageItem({
    required this.title,
    required this.subtitle,
    required this.rating,
    required this.price,
    required this.oldPrice,
    required this.discount,
    required this.imagePath,
    required this.categories,
    required this.inclusions,
  });

  final String title;
  final String subtitle;
  final String rating;
  final String price;
  final String oldPrice;
  final String discount;
  final String imagePath;
  final List<String> categories;
  final List<String> inclusions;
}

class _CategoryDestinationGroup {
  const _CategoryDestinationGroup(this.title, this.destinations);

  final String title;
  final List<String> destinations;
}

class _PackageDestinationEntry {
  const _PackageDestinationEntry(this.destination, this.groupTitle);

  final String destination;
  final String groupTitle;
}
