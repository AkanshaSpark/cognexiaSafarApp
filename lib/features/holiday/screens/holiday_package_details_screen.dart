import 'package:flutter/material.dart';

import 'package:cognexiai_safar/features/cab/screens/cab_home_screen.dart';
import 'package:cognexiai_safar/features/hotel/screens/hotel_search_screen.dart';
import 'package:cognexiai_safar/features/holiday/screens/holiday_traveller_details_screen.dart';
import 'package:cognexiai_safar/features/holiday/theme/holiday_app_theme.dart';
import 'package:cognexiai_safar/features/holiday/utils/holiday_responsive_utils.dart';
import 'package:cognexiai_safar/features/train/screens/train_search_screen.dart';
import 'package:cognexiai_safar/navigation/app_router.dart';

class HolidayPackageDetailsScreen extends StatelessWidget {
  const HolidayPackageDetailsScreen({
    super.key,
    required this.title,
    required this.duration,
    required this.imagePath,
    required this.price,
    required this.oldPrice,
    required this.rating,
    required this.inclusions,
  });

  final String title;
  final String duration;
  final String imagePath;
  final int price;
  final String oldPrice;
  final String rating;
  final List<String> inclusions;

  static const List<_DetailIconItem> _services = [
    _DetailIconItem(Icons.hotel, 'Hotels', _TravelService.hotels),
    _DetailIconItem(Icons.local_taxi, 'Cabs', _TravelService.cabs),
    _DetailIconItem(Icons.flight_takeoff, 'Flights', _TravelService.flights),
    _DetailIconItem(Icons.train, 'Trains', _TravelService.trains),
    _DetailIconItem(Icons.directions_bus, 'Buses', _TravelService.buses),
  ];

  static const List<_DetailIconItem> _highlights = [
    _DetailIconItem(Icons.account_balance_outlined, 'Ulunwatu Temple'),
    _DetailIconItem(Icons.groups_outlined, 'Nusa Penida Tour'),
    _DetailIconItem(Icons.pool_outlined, 'Water Sports'),
    _DetailIconItem(Icons.terrain_outlined, 'Kintamani Tour'),
  ];

  static const List<String> _defaultInclusions = [
    'Return Airfare',
    '5 Nights Accommodation',
    'Daily Breakfast',
    'Airport Transfers',
    'All Sightseeing as per itinerary',
  ];

  @override
  Widget build(BuildContext context) {
    final responsive = HolidayResponsiveUtils.of(context);
    final maxWidth = responsive.isDesktop
        ? 720.0
        : responsive.isTablet
            ? 620.0
            : double.infinity;

    return Scaffold(
      backgroundColor: HolidayAppTheme.pageBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF111827),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: IconButton(
          visualDensity: VisualDensity.compact,
          onPressed: () => Navigator.maybePop(context),
          icon: Icon(Icons.arrow_back, size: responsive.scaled(20)),
        ),
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: responsive.scaled(responsive.isSmallPhone ? 14 : 16),
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _hero(responsive)),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  responsive.horizontalPadding,
                  responsive.scaled(16),
                  responsive.horizontalPadding,
                  responsive.scaled(100),
                ),
                sliver: SliverList(
                  delegate: SliverChildListDelegate(
                    [
                      _iconRow(context, responsive, _services),
                      SizedBox(height: responsive.scaled(26)),
                      _sectionTitle(responsive, 'Highlights'),
                      SizedBox(height: responsive.scaled(14)),
                      _iconRow(context, responsive, _highlights, large: true),
                      SizedBox(height: responsive.scaled(26)),
                      _sectionTitle(responsive, 'Inclusions'),
                      SizedBox(height: responsive.scaled(12)),
                      ..._effectiveInclusions.map(
                        (item) => Padding(
                          padding:
                              EdgeInsets.only(bottom: responsive.scaled(12)),
                          child: _inclusionRow(responsive, item),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: _bottomBar(context, responsive),
        ),
      ),
    );
  }

  List<String> get _effectiveInclusions => inclusions.isEmpty
      ? _defaultInclusions
      : [
          'Return Airfare',
          '5 Nights Accommodation',
          ...inclusions,
          'Airport Transfers',
          'All Sightseeing as per itinerary',
        ];

  Widget _hero(HolidayResponsiveUtils responsive) => DecoratedBox(
        decoration: const BoxDecoration(color: Colors.white),
        child: SizedBox(
          height: responsive.scaled(responsive.isMobile ? 260 : 340),
          child: Image.asset(imagePath, fit: BoxFit.cover),
        ),
      );

  Widget _sectionTitle(HolidayResponsiveUtils responsive, String title) => Text(
        title,
        style: TextStyle(
          color: const Color(0xFF111827),
          fontSize: responsive.scaled(16),
          fontWeight: FontWeight.w900,
        ),
      );

  Widget _iconRow(
    BuildContext context,
    HolidayResponsiveUtils responsive,
    List<_DetailIconItem> items, {
    bool large = false,
  }) =>
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: items
            .map(
              (item) => Flexible(
                child: InkWell(
                  onTap: item.service == null
                      ? null
                      : () => _openTravelService(context, item.service!),
                  borderRadius: BorderRadius.circular(28),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: responsive.scaled(3),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: responsive.scaled(large ? 48 : 36),
                          height: responsive.scaled(large ? 48 : 36),
                          decoration: const BoxDecoration(
                            color: HolidayAppTheme.primaryGoldSoft,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            item.icon,
                            color: HolidayAppTheme.primaryGold,
                            size: responsive.scaled(large ? 21 : 18),
                          ),
                        ),
                        SizedBox(height: responsive.scaled(7)),
                        Text(
                          item.label,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: const Color(0xFF111827),
                            fontSize: responsive.scaled(10),
                            fontWeight: FontWeight.w700,
                            height: 1.15,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )
            .toList(),
      );

  void _openTravelService(BuildContext context, _TravelService service) {
    switch (service) {
      case _TravelService.hotels:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const HotelSearchScreen()),
        );
      case _TravelService.cabs:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CabHomeScreen()),
        );
      case _TravelService.flights:
        Navigator.pushNamed(context, AppRouter.flights);
      case _TravelService.trains:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => TrainSearchScreen()),
        );
      case _TravelService.buses:
        Navigator.pushNamed(context, AppRouter.busSearch);
    }
  }

  Widget _inclusionRow(HolidayResponsiveUtils responsive, String title) => Row(
        children: [
          Container(
            width: responsive.scaled(18),
            height: responsive.scaled(18),
            decoration: const BoxDecoration(
              color: HolidayAppTheme.primaryGoldSoft,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.check,
              color: HolidayAppTheme.primaryGold,
              size: responsive.scaled(12),
            ),
          ),
          SizedBox(width: responsive.scaled(10)),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: const Color(0xFF374151),
                fontSize: responsive.scaled(12),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      );

  Widget _bottomBar(BuildContext context, HolidayResponsiveUtils responsive) =>
      SafeArea(
        top: false,
        child: Container(
          padding: EdgeInsets.fromLTRB(
            responsive.horizontalPadding,
            responsive.scaled(10),
            responsive.horizontalPadding,
            responsive.scaled(10),
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF111827).withValues(alpha: 0.09),
                blurRadius: 16,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Rs ${_formatPrice(price)}',
                      style: TextStyle(
                        color: HolidayAppTheme.primaryGold,
                        fontSize: responsive.scaled(21),
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(width: responsive.scaled(8)),
                    Padding(
                      padding: EdgeInsets.only(bottom: responsive.scaled(3)),
                      child: Text(
                        oldPrice,
                        style: TextStyle(
                          color: const Color(0xFF9CA3AF),
                          fontSize: responsive.scaled(11),
                          fontWeight: FontWeight.w700,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: responsive.scaled(120),
                height: responsive.scaled(44),
                child: FilledButton(
                  onPressed: () => _continueToBooking(context),
                  style: FilledButton.styleFrom(
                    backgroundColor: HolidayAppTheme.primaryGold,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(7),
                    ),
                  ),
                  child: Text(
                    'Book Now',
                    style: TextStyle(
                      fontSize: responsive.scaled(13),
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );

  void _continueToBooking(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HolidayTravellerDetailsScreen(
          packageTitle: title,
          packageImagePath: imagePath,
          packageDuration: duration,
          totalFare: price,
        ),
      ),
    );
  }

  String _formatPrice(int value) {
    final text = value.toString();
    if (text.length <= 3) return text;
    final last = text.substring(text.length - 3);
    final head = text.substring(0, text.length - 3);
    final groups = <String>[];
    for (var i = head.length; i > 0; i -= 2) {
      final start = i - 2 < 0 ? 0 : i - 2;
      groups.insert(0, head.substring(start, i));
    }
    return '${groups.join(',')},$last';
  }
}

class _DetailIconItem {
  const _DetailIconItem(this.icon, this.label, [this.service]);

  final IconData icon;
  final String label;
  final _TravelService? service;
}

enum _TravelService { hotels, cabs, flights, trains, buses }
