import 'dart:async';

import 'package:flutter/material.dart';
import 'package:cognexiai_safar/features/cab/screens/cab_home_screen.dart';
import 'package:cognexiai_safar/features/holiday/screens/holiday_home_screen.dart';
import 'package:cognexiai_safar/features/train/screens/train_search_screen.dart';

import '../../../core/services/offers_api_service.dart';
import '../../../navigation/app_router.dart';
import '../../hotel/screens/hotel_search_screen.dart';
import '../constants/app_constants.dart';
import '../models/offer_model.dart';
import 'special_savings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color _primaryBlue = Color(0xFF1565C0);
  static const Color _pageBackground = Color(0xFFF5F7FA);

  static const List<_PromoSlideData> _promoSlides = [
    _PromoSlideData(
      gradient: [Colors.black, Colors.black],
      headline: '',
      subtitle: '',
      imageUrl: 'assets/images/flight.jpg',
    ),
    _PromoSlideData(
      gradient: [Colors.black, Colors.black],
      headline: '',
      subtitle: '',
      imageUrl: 'assets/images/hotel.jpg',
    ),
    _PromoSlideData(
      gradient: [Colors.black, Colors.black],
      headline: '',
      subtitle: '',
      imageUrl: 'assets/images/train.jpg',
    ),
    _PromoSlideData(
      gradient: [Colors.black, Colors.black],
      headline: '',
      subtitle: '',
      imageUrl: 'assets/images/bus.jpg',
    ),
    _PromoSlideData(
      gradient: [Colors.black, Colors.black],
      headline: '',
      subtitle: '',
      imageUrl: 'assets/images/cab.jpg',
    ),
    _PromoSlideData(
      gradient: [Colors.black, Colors.black],
      headline: '',
      subtitle: '',
      imageUrl: 'assets/images/holiday.png',
    ),
  ];

  final PageController _promoPageController =
      PageController(viewportFraction: 0.92);
  Timer? _promoTimer;
  int _activePromoIndex = 0;
  int _selectedSavingsTab = 0;
  final OffersApiService _offersApiService = OffersApiService();
  List<OfferModel> _offers = const [];
  bool _isLoadingOffers = false;
  String? _offersError;
  int _offersRequestId = 0;

  final List<String> _savingsTabs = const [
    'On the Rise',
    AppConstants.flights,
    AppConstants.hotels,
    AppConstants.buses,
    AppConstants.trains,
    AppConstants.holidays,
    AppConstants.cabs,
  ];

  final List<_CategoryItem> _categories = const [
    _CategoryItem(
      icon: Icons.flight_takeoff,
      label: AppConstants.flights,
      subtitle: 'Find best flight deals',
      circleBg: Color(0xFFE3F2FD),
      iconColor: Color(0xFF1E88E5),
    ),
    _CategoryItem(
      icon: Icons.hotel,
      label: AppConstants.hotels,
      subtitle: 'Book top-rated stays',
      circleBg: Color(0xFFF3E5F5),
      iconColor: Color(0xFF8E24AA),
    ),
    _CategoryItem(
      icon: Icons.local_taxi,
      label: AppConstants.cabs,
      subtitle: 'Quick city transfers',
      circleBg: Color.fromARGB(255, 255, 233, 201),
      iconColor: Color(0xFFC89200),
    ),
    _CategoryItem(
      icon: Icons.train,
      label: AppConstants.trains,
      subtitle: 'Discover train routes',
      circleBg: Color.fromARGB(255, 253, 234, 204),
      iconColor: Color.fromARGB(255, 251, 138, 0),
    ),
    _CategoryItem(
      icon: Icons.beach_access,
      label: AppConstants.holidays,
      subtitle: 'Curated holiday plans',
      circleBg: Color(0xFFFCE4EC),
      iconColor: Color(0xFFD81B60),
    ),
    _CategoryItem(
      icon: Icons.directions_bus,
      label: AppConstants.buses,
      subtitle: 'Comfortable bus rides',
      circleBg: Color(0xFFE8F5E9),
      iconColor: Color(0xFF43A047),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _fetchSavingsOffers(_savingsTabs[_selectedSavingsTab]);
    _promoTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!_promoPageController.hasClients) {
        return;
      }
      final nextPage = (_activePromoIndex + 1) % _promoSlides.length;
      _promoPageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
      );
    });
  }

  Future<void> _fetchSavingsOffers(String category) async {
    final requestId = ++_offersRequestId;
    setState(() {
      _isLoadingOffers = true;
      _offersError = null;
    });

    try {
      final offers = await _offersApiService.fetchOffers(category);
      if (!mounted || requestId != _offersRequestId) {
        return;
      }
      setState(() {
        _offers = offers;
        _isLoadingOffers = false;
      });
    } catch (_) {
      if (!mounted || requestId != _offersRequestId) {
        return;
      }
      setState(() {
        _offers = const [];
        _isLoadingOffers = false;
        _offersError = 'Unable to load. Tap to retry';
      });
    }
  }

  @override
  void dispose() {
    _promoTimer?.cancel();
    _promoPageController.dispose();
    _offersApiService.dispose();
    super.dispose();
  }

  void _handleCategoryTap(String categoryLabel) {
    if (categoryLabel == AppConstants.hotels) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const HotelSearchScreen(),
        ),
      );
    }
    if (categoryLabel == AppConstants.buses) {
      Navigator.pushNamed(context, '/bus-search');
    }
    if (categoryLabel == AppConstants.flights) {
      Navigator.pushNamed(context, '/flights');
    }
    if (categoryLabel == AppConstants.cabs) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const CabHomeScreen(),
        ),
      );
    }
    if (categoryLabel == AppConstants.holidays) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const HolidayHomeScreen(),
        ),
      );
    }
    if (categoryLabel == AppConstants.trains) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => TrainSearchScreen(),
        ),
      );
    }
  }

  void _openNotifications() {
    Navigator.pushNamed(context, AppRouter.notifications);
  }

  double _horizontalPaddingForWidth(double maxWidth) {
    if (maxWidth >= 1200) {
      return 32;
    }
    if (maxWidth >= 700) {
      return 24;
    }
    return 16;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        return Scaffold(
          backgroundColor: _pageBackground,
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeroSection(context, maxWidth),
                const SizedBox(height: 16),
                _buildCategoriesSection(maxWidth),
                const SizedBox(height: 20),
                _buildSpecialOfferCarousel(maxWidth),
                const SizedBox(height: 22),
                _buildTopOffersSection(maxWidth),
                const SizedBox(height: 18),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeroSection(BuildContext context, double maxWidth) {
    final topInset = MediaQuery.of(context).padding.top;
    final horizontalPadding = _horizontalPaddingForWidth(maxWidth);
    final heroHeight = maxWidth >= 900 ? 338.0 : 316.0;
    final heroBodyHeight = maxWidth >= 900 ? 278.0 : 262.0;

    return SizedBox(
      height: heroHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // 🔥 BACKGROUND IMAGE (NO SHADOW)
          Container(
            height: heroBodyHeight,
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              topInset + 8,
              horizontalPadding,
              16,
            ),
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/images/home.jpg"),
                fit: BoxFit.cover,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(34),
                bottomRight: Radius.circular(34),
              ),
            ),

            // ✅ DIRECT CONTENT (NO OVERLAY)
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 🔹 Top Icons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(Icons.menu, color: Colors.white),
                    ),
                    IconButton(
                      onPressed: _openNotifications,
                      icon: const Icon(
                        Icons.notifications_outlined,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // 🔍 SEARCH BAR
          Positioned(
            left: horizontalPadding,
            right: horizontalPadding,
            bottom: 0,
            child: Card(
              elevation: 4,
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                child: Row(
                  children: const [
                    Icon(Icons.search, color: Color(0xFF1565C0)),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Search your destination',
                        style: TextStyle(
                          color: Color(0xFF9AA5B1),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Icon(Icons.mic_none, color: Color(0xFF1565C0)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriesSection(double maxWidth) {
    final horizontalPadding = _horizontalPaddingForWidth(maxWidth);
    final cardHeight = maxWidth >= 1200
        ? 144.0
        : maxWidth >= 900
            ? 138.0
            : maxWidth >= 700
                ? 134.0
                : 130.0;
    final sectionMaxWidth = maxWidth >= 1200 ? 980.0 : double.infinity;
    final categoryItems = _categories.take(6).toList(growable: false);
    final gridSpacing = maxWidth >= 700 ? 12.0 : 10.0;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: sectionMaxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Explore Categories',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1F2933),
                ),
              ),
              const SizedBox(height: 12),
              GridView.builder(
                itemCount: categoryItems.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: gridSpacing,
                  mainAxisSpacing: gridSpacing,
                  mainAxisExtent: cardHeight,
                ),
                itemBuilder: (context, index) {
                  final item = categoryItems[index];
                  return Material(
                    color: Colors.white,
                    elevation: 1.5,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => _handleCategoryTap(item.label),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 38,
                              width: 38,
                              decoration: BoxDecoration(
                                color: item.circleBg,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(item.icon,
                                  color: item.iconColor, size: 20),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              item.label,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                color: Color(0xFF1F2933),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.subtitle,
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 11,
                                color: Color(0xFF7B8794),
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSpecialOfferCarousel(double maxWidth) {
    final horizontalPadding = _horizontalPaddingForWidth(maxWidth);
    final promoHeight = maxWidth >= 800 ? 150.0 : 126.0;

    final slides = _promoSlides;

    return Column(
      children: [
        SizedBox(
          height: promoHeight,
          child: PageView.builder(
            controller: _promoPageController,
            onPageChanged: (index) {
              if (!mounted) return;
              setState(() {
                _activePromoIndex = index;
              });
            },
            itemCount: slides.length,
            itemBuilder: (context, index) {
              final slide = slides[index];

              return Container(
                margin: EdgeInsets.symmetric(horizontal: horizontalPadding),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),

                  // ✅ ONLY IMAGE (NO TEXT)
                  image: DecorationImage(
                    image: AssetImage(slide.imageUrl),
                    fit: BoxFit.cover,
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 12),

        // 🔵 DOT INDICATOR (same)
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(slides.length, (index) {
            final isActive = _activePromoIndex == index;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: isActive ? 18 : 10,
              height: 10,
              decoration: BoxDecoration(
                color: isActive ? _primaryBlue : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isActive ? _primaryBlue : Colors.grey,
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildTopOffersSection(double maxWidth) {
    final horizontalPadding = _horizontalPaddingForWidth(maxWidth);
    final selectedTabLabel = _savingsTabs[_selectedSavingsTab];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Special Savings',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1F2933),
                ),
              ),
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SpecialSavingsScreen(
                        initialCategory: selectedTabLabel,
                      ),
                    ),
                  );
                },
                child: const Text(
                  'View All >',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _primaryBlue,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            itemBuilder: (context, index) {
              final label = _savingsTabs[index];
              final isSelected = _selectedSavingsTab == index;
              return InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  if (_selectedSavingsTab == index) {
                    return;
                  }
                  setState(() {
                    _selectedSavingsTab = index;
                  });
                  _fetchSavingsOffers(label);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  decoration: BoxDecoration(
                    color: isSelected ? _primaryBlue : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color:
                          isSelected ? _primaryBlue : const Color(0xFFD8DEE6),
                    ),
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      color:
                          isSelected ? Colors.white : const Color(0xFF52606D),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              );
            },
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemCount: _savingsTabs.length,
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: _buildSavingsContent(selectedTabLabel),
          ),
        ),
      ],
    );
  }

  Widget _buildSavingsContent(String selectedTabLabel) {
    if (_isLoadingOffers) {
      return const SizedBox(
        key: ValueKey('offers-loading'),
        height: 180,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_offersError != null) {
      return Material(
        key: ValueKey('offers-error-$selectedTabLabel'),
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _fetchSavingsOffers(selectedTabLabel),
          child: SizedBox(
            height: 160,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Unable to load. Tap to retry',
                    style: TextStyle(
                      color: Color(0xFF52606D),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => _fetchSavingsOffers(selectedTabLabel),
                    child: const Text(
                      'Retry',
                      style: TextStyle(
                        color: _primaryBlue,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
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

    if (_offers.isEmpty) {
      return SizedBox(
        key: ValueKey('offers-empty-$selectedTabLabel'),
        height: 160,
        child: const Center(
          child: Text(
            'No offers available right now.',
            style: TextStyle(
              color: Color(0xFF52606D),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    }

    return SizedBox(
      key: ValueKey('offers-list-$selectedTabLabel'),
      height: 220,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(_offers.length, (index) {
            return Padding(
              padding: EdgeInsets.only(
                right: index == _offers.length - 1 ? 0 : 12,
              ),
              child: SizedBox(
                width: 200,
                height: 220,
                child: _SavingsOfferCard(offer: _offers[index]),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _VehicleImage extends StatelessWidget {
  const _VehicleImage({
    required this.imagePath,
    required this.width,
    required this.height,
  });

  final String imagePath;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: _buildImage(),
      ),
    );
  }

  Widget _buildImage() {
    final trimmedPath = imagePath.trim();
    final isNetwork =
        trimmedPath.startsWith('http://') || trimmedPath.startsWith('https://');

    if (isNetwork) {
      return Image.network(
        trimmedPath,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return const ColoredBox(
            color: Color(0xFFE5E7EB),
            child: Center(
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) => _buildFallback(),
      );
    }

    return Image.asset(
      trimmedPath,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => _buildFallback(),
    );
  }

  Widget _buildFallback() {
    return const ColoredBox(
      color: Color(0xFFE5E7EB),
      child: Icon(Icons.image_not_supported_outlined),
    );
  }
}

class _SavingsOfferCard extends StatelessWidget {
  const _SavingsOfferCard({required this.offer});

  final OfferModel offer;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 2,
      shadowColor: const Color(0x22000000),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Offer details coming soon!')),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 82,
                width: double.infinity,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: ClipRRect(
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(12),
                          topRight: Radius.circular(12),
                        ),
                        child: _VehicleImage(
                          imagePath: offer.imageUrl,
                          width: double.infinity,
                          height: 110,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 7,
                      right: 7,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.82),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          "T&C'S APPLY",
                          style: TextStyle(
                            color: Color(0xFF6B7280),
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 7),
              Text(
                offer.title,
                style: const TextStyle(
                  color: Color(0xFF111827),
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  height: 1.12,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                offer.subtitle,
                style: const TextStyle(
                  color: Color(0xFF6B7280),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  height: 1.22,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const Spacer(),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Offer details coming soon!'),
                      ),
                    );
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF1565C0),
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(78, 26),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    offer.buttonText,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PromoSlideData {
  const _PromoSlideData({
    required this.gradient,
    required this.headline,
    required this.subtitle,
    required this.imageUrl,
  });

  final List<Color> gradient;
  final String headline;
  final String subtitle;
  final String imageUrl;
}

class _CategoryItem {
  const _CategoryItem({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.circleBg,
    required this.iconColor,
  });

  final IconData icon;
  final String label;
  final String subtitle;
  final Color circleBg;
  final Color iconColor;
}
