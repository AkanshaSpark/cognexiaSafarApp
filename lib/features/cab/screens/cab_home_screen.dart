import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:cognexiai_safar/features/cab/screens/cab_booking_details_screen.dart';
import 'package:cognexiai_safar/features/cab/services/cab_location_service.dart';
import 'package:cognexiai_safar/features/cab/theme/cab_app_theme.dart';
import 'package:cognexiai_safar/features/cab/utils/cab_responsive_utils.dart';

class CabHomeScreen extends StatefulWidget {
  const CabHomeScreen({super.key});

  @override
  State<CabHomeScreen> createState() => _HomeScreenState();
}

enum _TripMode { oneWay, roundTrip, hourlyRental, outstation }

class _HomeScreenState extends State<CabHomeScreen> {
  _TripMode _selectedTripMode = _TripMode.oneWay;
  int _selectedRideIndex = 0;
  final GlobalKey _rideResultsKey = GlobalKey();
  late DateTime _journeyDate;
  TimeOfDay _pickupTime = const TimeOfDay(hour: 10, minute: 30);

  static const List<String> _popularRoutes = [
    'Delhi to Airport',
    'Delhi to Gurgaon',
    'Delhi to Noida',
    'Delhi to Agra',
  ];
  static const String _defaultPickupLocation = '';
  static const String _defaultDropLocation = '';
  late String _pickupLocation;
  late String _dropLocation;

  static const List<_RideInfo> _rideOptions = [
    _RideInfo(
      name: 'Mini',
      details: '4 Seater  |  Hatchback',
      passengers: 4,
      bags: 2,
      fare: 'Rs 1,199',
      imagePath: 'assets/cab/images/cabimage/wagnor.jpg',
    ),
    _RideInfo(
      name: 'Sedan',
      details: '4 Seater  |  Sedan',
      passengers: 4,
      bags: 3,
      fare: 'Rs 1,499',
      imagePath: 'assets/cab/images/cabimage/inovo.jpg',
    ),
    _RideInfo(
      name: 'SUV',
      details: '6 Seater  |  SUV',
      passengers: 6,
      bags: 4,
      fare: 'Rs 1,899',
      imagePath: 'assets/cab/images/cabimage/xuv.jpg',
    ),
    _RideInfo(
      name: 'Luxury',
      details: '4 Seater  |  Luxury',
      passengers: 4,
      bags: 3,
      fare: 'Rs 2,599',
      imagePath: 'assets/cab/images/cabimage/volvo.jpg',
    ),
  ];

  static const List<_BenefitItem> _benefits = [
    _BenefitItem(
      icon: Icons.sell_outlined,
      title: 'Best Prices',
      subtitle: 'Guaranteed',
    ),
    _BenefitItem(
      icon: Icons.verified_user_outlined,
      title: 'Verified Drivers',
      subtitle: 'Safe & Secure',
    ),
    _BenefitItem(
      icon: Icons.headset_mic_outlined,
      title: '24x7 Support',
      subtitle: 'We are here',
    ),
    _BenefitItem(
      icon: Icons.cancel_outlined,
      title: 'Easy Cancellations',
      subtitle: 'Hassle-free',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _journeyDate = DateTime.now().add(const Duration(days: 15));
    _pickupLocation = _defaultPickupLocation;
    _dropLocation = _defaultDropLocation;
  }

  @override
  Widget build(BuildContext context) {
    final responsive = CabResponsiveUtils.of(context);
    final edgePadding = responsive.horizontalPadding;
    final cardRadius = responsive.scaled(14);

    return Scaffold(
      backgroundColor: CabAppTheme.pageBackground,
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFFFFF),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: const Color(0xFF101828),
        centerTitle: true,
        title: Text(
          'Cabs',
          style: TextStyle(
            fontSize: responsive.scaled(20),
            fontWeight: FontWeight.w700,
          ),
        ),
        leading: IconButton(
          onPressed: () => Navigator.maybePop(context),
          icon: Icon(Icons.arrow_back, size: responsive.scaled(22)),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: responsive.scaled(8)),
            child: TextButton.icon(
              onPressed: _showOffersSheet,
              icon: Icon(Icons.favorite_border, size: responsive.scaled(18)),
              label: Text(
                'Offers',
                style: TextStyle(
                  fontSize: responsive.scaled(12.5),
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF1F2937),
                padding:
                    EdgeInsets.symmetric(horizontal: responsive.scaled(10)),
              ),
            ),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final maxWidth = constraints.maxWidth >= 980
              ? 720.0
              : (constraints.maxWidth >= 700 ? 620.0 : double.infinity);

          return Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  edgePadding,
                  responsive.scaled(6),
                  edgePadding,
                  responsive.scaled(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildPickupCard(responsive, cardRadius),
                    SizedBox(height: responsive.scaled(10)),
                    _buildDateTimeCard(responsive, cardRadius),
                    SizedBox(height: responsive.scaled(12)),
                    SizedBox(
                      width: double.infinity,
                      height: responsive.scaled(50),
                      child: ElevatedButton(
                        onPressed: _showRideOptions,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFC89200),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(cardRadius),
                          ),
                        ),
                        child: Text(
                          'Search Cabs',
                          style: TextStyle(
                            fontSize: responsive.scaled(18),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: responsive.scaled(10)),
                    _buildOfferBanner(responsive, cardRadius),
                    SizedBox(height: responsive.scaled(18)),
                    Text(
                      'Trip Options',
                      style: TextStyle(
                        fontSize: responsive.scaled(24) * 0.8,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    SizedBox(height: responsive.scaled(10)),
                    _buildTripOptionGrid(responsive),
                    SizedBox(height: responsive.scaled(16)),
                    Text(
                      'Popular Routes',
                      style: TextStyle(
                        fontSize: responsive.scaled(24) * 0.8,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    SizedBox(height: responsive.scaled(10)),
                    Wrap(
                      spacing: responsive.scaled(8),
                      runSpacing: responsive.scaled(8),
                      children: _popularRoutes
                          .map((route) => Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: responsive.scaled(16),
                                  vertical: responsive.scaled(9),
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFFFFF),
                                  borderRadius: BorderRadius.circular(
                                    responsive.scaled(22),
                                  ),
                                ),
                                child: Text(
                                  route,
                                  style: TextStyle(
                                    fontSize: responsive.scaled(13),
                                    color: const Color(0xFF334155),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ))
                          .toList(),
                    ),
                    SizedBox(height: responsive.scaled(16)),
                    KeyedSubtree(
                      key: _rideResultsKey,
                      child: Text(
                        'Choose Your Ride',
                        style: TextStyle(
                          fontSize: responsive.scaled(24) * 0.8,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF0F172A),
                        ),
                      ),
                    ),
                    SizedBox(height: responsive.scaled(10)),
                    ListView.separated(
                      itemCount: _rideOptions.length,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      separatorBuilder: (_, __) =>
                          SizedBox(height: responsive.scaled(10)),
                      itemBuilder: (context, index) =>
                          _buildRideCard(responsive, cardRadius, index),
                    ),
                    SizedBox(height: responsive.scaled(14)),
                    _buildBenefitGrid(responsive),
                    SizedBox(height: responsive.scaled(16)),
                    _buildBottomOfferStrip(responsive, cardRadius),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPickupCard(CabResponsiveUtils responsive, double radius) =>
      Container(
        padding: EdgeInsets.all(responsive.scaled(14)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: const Color(0xFFE5E7EB)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0D101828),
              offset: Offset(0, 1),
              blurRadius: 3,
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                children: [
                  _buildLocationRow(
                    responsive: responsive,
                    title: 'Pickup Location',
                    location: _pickupLocation,
                    isPickup: true,
                    onTap: _openPickupLocationOptions,
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: responsive.scaled(10),
                    ),
                    child: const Divider(height: 1, color: Color(0xFFE5E7EB)),
                  ),
                  _buildLocationRow(
                    responsive: responsive,
                    title: 'Drop Location',
                    location: _dropLocation,
                    isPickup: false,
                    onTap: () => _openManualLocationChooser(isPickup: false),
                  ),
                ],
              ),
            ),
            SizedBox(width: responsive.scaled(10)),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _swapPickupAndDropLocations,
                borderRadius: BorderRadius.circular(responsive.scaled(19)),
                child: Ink(
                  width: responsive.scaled(40),
                  height: responsive.scaled(40),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFFFFFFF),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x12000000),
                        blurRadius: 6,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.swap_vert_rounded,
                    color: const Color(0xFF334155),
                    size: responsive.scaled(20),
                  ),
                ),
              ),
            ),
          ],
        ),
      );

  Widget _buildLocationRow({
    required CabResponsiveUtils responsive,
    required String title,
    required String location,
    required bool isPickup,
    required VoidCallback onTap,
  }) {
    final hasLocation = location.trim().isNotEmpty;
    final displayLocation = hasLocation
        ? location
        : (isPickup ? 'Select pickup location' : 'Select drop location');

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(responsive.scaled(10)),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: responsive.scaled(2)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: responsive.scaled(24),
              child: Column(
                children: [
                  Container(
                    width: responsive.scaled(12),
                    height: responsive.scaled(12),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      border: Border.all(
                        color: const Color(0xFFC89200),
                        width: responsive.scaled(2),
                      ),
                    ),
                  ),
                  if (isPickup)
                    Container(
                      width: responsive.scaled(2),
                      height: responsive.scaled(26),
                      margin:
                          EdgeInsets.symmetric(vertical: responsive.scaled(3)),
                      decoration: BoxDecoration(
                        color: const Color(0xFFC89200).withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(width: responsive.scaled(8)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: responsive.scaled(12),
                      color: const Color(0xFF64748B),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: responsive.scaled(4)),
                  Text(
                    displayLocation,
                    style: TextStyle(
                      fontSize: responsive.scaled(14.5),
                      color: hasLocation
                          ? const Color(0xFF111827)
                          : const Color(0xFF94A3B8),
                      fontWeight:
                          hasLocation ? FontWeight.w700 : FontWeight.w600,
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

  Widget _buildDateTimeCard(CabResponsiveUtils responsive, double radius) =>
      InkWell(
        onTap: _pickDateAndTime,
        borderRadius: BorderRadius.circular(radius),
        child: Container(
          padding: EdgeInsets.all(responsive.scaled(14)),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Row(
            children: [
              Expanded(
                child: _buildDateTimeColumn(
                  responsive: responsive,
                  icon: Icons.calendar_today_outlined,
                  title: 'Journey Date',
                  value: DateFormat('dd MMM, EEE').format(_journeyDate),
                ),
              ),
              Container(
                width: 1,
                height: responsive.scaled(40),
                color: const Color(0xFFE5E7EB),
              ),
              Expanded(
                child: _buildDateTimeColumn(
                  responsive: responsive,
                  icon: Icons.access_time_outlined,
                  title: 'Pickup Time',
                  value: _pickupTime.format(context),
                ),
              ),
            ],
          ),
        ),
      );

  Widget _buildDateTimeColumn({
    required CabResponsiveUtils responsive,
    required IconData icon,
    required String title,
    required String value,
  }) =>
      Padding(
        padding: EdgeInsets.symmetric(horizontal: responsive.scaled(8)),
        child: Row(
          children: [
            Icon(icon,
                size: responsive.scaled(18), color: const Color(0xFFC89200)),
            SizedBox(width: responsive.scaled(8)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: responsive.scaled(12),
                      color: const Color(0xFF64748B),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: responsive.scaled(2)),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: responsive.scaled(16),
                      color: const Color(0xFF0F172A),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _buildTripOptionGrid(CabResponsiveUtils responsive) {
    final options = [
      (
        mode: _TripMode.oneWay,
        icon: Icons.local_taxi_outlined,
        title: 'One Way',
        subtitle: 'Drop at airport',
      ),
      (
        mode: _TripMode.roundTrip,
        icon: Icons.sync_alt,
        title: 'Round Trip',
        subtitle: 'Return to city',
      ),
      (
        mode: _TripMode.hourlyRental,
        icon: Icons.schedule_outlined,
        title: 'Hourly Rental',
        subtitle: 'Travel by the hour',
      ),
      (
        mode: _TripMode.outstation,
        icon: Icons.map_outlined,
        title: 'Outstation',
        subtitle: 'Ride outstation',
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompactMobile = constraints.maxWidth < 430;
        final crossAxisCount = isCompactMobile ? 2 : 4;
        final spacing = responsive.scaled(8);
        final tileHeight =
            isCompactMobile ? responsive.scaled(102) : responsive.scaled(118);

        return GridView.builder(
          itemCount: options.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: spacing,
            crossAxisSpacing: spacing,
            mainAxisExtent: tileHeight,
          ),
          itemBuilder: (context, index) {
            final option = options[index];
            final isSelected = option.mode == _selectedTripMode;

            return InkWell(
              onTap: () => setState(() => _selectedTripMode = option.mode),
              borderRadius: BorderRadius.circular(responsive.scaled(14)),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: responsive.scaled(8),
                  vertical: responsive.scaled(10),
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(responsive.scaled(14)),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFFC89200)
                        : const Color(0xFFE5E7EB),
                    width: isSelected ? 1.8 : 1.0,
                  ),
                  boxShadow: isSelected
                      ? const [
                          BoxShadow(
                            color: Color(0x26C89200),
                            blurRadius: 8,
                            offset: Offset(0, 3),
                          ),
                        ]
                      : null,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      option.icon,
                      color: isSelected
                          ? const Color(0xFFC89200)
                          : const Color(0xFF334155),
                      size: responsive.scaled(22),
                    ),
                    SizedBox(height: responsive.scaled(8)),
                    Text(
                      option.title,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: responsive.scaled(isCompactMobile ? 13 : 14),
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    SizedBox(height: responsive.scaled(2)),
                    Text(
                      option.subtitle,
                      textAlign: TextAlign.center,
                      maxLines: isCompactMobile ? 1 : 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: responsive.scaled(isCompactMobile ? 11 : 12),
                        color: const Color(0xFF64748B),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildOfferBanner(CabResponsiveUtils responsive, double radius) =>
      ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Image.asset(
          'assets/cab/images/cabimage/template.png',
          width: double.infinity,
          height: responsive.scaled(92),
          fit: BoxFit.cover,
        ),
      );

  Widget _buildRideCard(
      CabResponsiveUtils responsive, double radius, int index) {
    final ride = _rideOptions[index];
    final isSelected = index == _selectedRideIndex;

    return InkWell(
      onTap: () => _onRideTapped(index),
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        padding: EdgeInsets.all(responsive.scaled(10)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(
            color:
                isSelected ? const Color(0xFFC89200) : const Color(0xFFE5E7EB),
            width: isSelected ? 1.4 : 1.0,
          ),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(responsive.scaled(10)),
              child: Image.asset(
                ride.imagePath,
                width: responsive.scaled(84),
                height: responsive.scaled(56),
                fit: BoxFit.cover,
              ),
            ),
            SizedBox(width: responsive.scaled(10)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        ride.name,
                        style: TextStyle(
                          fontSize: responsive.scaled(17),
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF111827),
                        ),
                      ),
                      SizedBox(width: responsive.scaled(4)),
                      Icon(
                        Icons.info_outline,
                        size: responsive.scaled(14),
                        color: const Color(0xFF9CA3AF),
                      ),
                    ],
                  ),
                  SizedBox(height: responsive.scaled(3)),
                  Text(
                    ride.details,
                    style: TextStyle(
                      fontSize: responsive.scaled(12),
                      color: const Color(0xFF64748B),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: responsive.scaled(4)),
                  Row(
                    children: [
                      Icon(
                        Icons.person_outline,
                        size: responsive.scaled(14),
                        color: const Color(0xFF475569),
                      ),
                      SizedBox(width: responsive.scaled(3)),
                      Text(
                        '${ride.passengers}',
                        style: TextStyle(
                          fontSize: responsive.scaled(12),
                          color: const Color(0xFF475569),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: responsive.scaled(12)),
                      Icon(
                        Icons.work_outline,
                        size: responsive.scaled(14),
                        color: const Color(0xFF475569),
                      ),
                      SizedBox(width: responsive.scaled(3)),
                      Text(
                        '${ride.bags}',
                        style: TextStyle(
                          fontSize: responsive.scaled(12),
                          color: const Color(0xFF475569),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(width: responsive.scaled(10)),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  ride.fare,
                  style: TextStyle(
                    fontSize: responsive.scaled(18),
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                Text(
                  'Total Fare',
                  style: TextStyle(
                    fontSize: responsive.scaled(11.5),
                    color: const Color(0xFF64748B),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: responsive.scaled(5)),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: responsive.scaled(6),
                    vertical: responsive.scaled(2),
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFCF8EA),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '20% OFF',
                    style: TextStyle(
                      fontSize: responsive.scaled(10.5),
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFC89200),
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

  Widget _buildBenefitGrid(CabResponsiveUtils responsive) => LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 580;
          final cardWidth = wide
              ? (constraints.maxWidth - responsive.scaled(18)) / 4
              : (constraints.maxWidth - responsive.scaled(10)) / 2;

          return Wrap(
            spacing: responsive.scaled(6),
            runSpacing: responsive.scaled(6),
            children: _benefits
                .map(
                  (benefit) => SizedBox(
                    width: cardWidth,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: responsive.scaled(8),
                        vertical: responsive.scaled(10),
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius:
                            BorderRadius.circular(responsive.scaled(10)),
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            benefit.icon,
                            size: responsive.scaled(18),
                            color: const Color(0xFFC89200),
                          ),
                          SizedBox(height: responsive.scaled(6)),
                          Text(
                            benefit.title,
                            style: TextStyle(
                              fontSize: responsive.scaled(12.5),
                              color: const Color(0xFF0F172A),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            benefit.subtitle,
                            style: TextStyle(
                              fontSize: responsive.scaled(11.5),
                              color: const Color(0xFF64748B),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
                .toList(),
          );
        },
      );

  Widget _buildBottomOfferStrip(CabResponsiveUtils responsive, double radius) =>
      Container(
        width: double.infinity,
        padding: EdgeInsets.all(responsive.scaled(12)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: const Color(0xFFF8EFD8)),
        ),
        child: Row(
          children: [
            Container(
              width: responsive.scaled(40),
              height: responsive.scaled(40),
              decoration: BoxDecoration(
                color: CabAppTheme.pageBackground,
                borderRadius: BorderRadius.circular(responsive.scaled(12)),
              ),
              child: Icon(
                Icons.account_balance_wallet_outlined,
                color: const Color(0xFFC89200),
                size: responsive.scaled(22),
              ),
            ),
            SizedBox(width: responsive.scaled(10)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Save More on Cabs!',
                    style: TextStyle(
                      fontSize: responsive.scaled(16),
                      color: const Color(0xFF0F172A),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: responsive.scaled(2)),
                  Text(
                    'Apply best offers & save on every ride.',
                    style: TextStyle(
                      fontSize: responsive.scaled(12),
                      color: const Color(0xFF475569),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: responsive.scaled(8)),
            ElevatedButton(
              onPressed: _showOffersSheet,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFFC89200),
                elevation: 0,
                side: const BorderSide(color: Color(0xFFF8EFD8)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(responsive.scaled(12)),
                ),
                padding: EdgeInsets.symmetric(
                  horizontal: responsive.scaled(14),
                  vertical: responsive.scaled(10),
                ),
              ),
              child: Text(
                'View All Offers',
                style: TextStyle(
                  fontSize: responsive.scaled(12),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      );

  Future<void> _openPickupLocationOptions() async {
    final selectedOption = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (sheetContext) {
        final responsive = CabResponsiveUtils.of(sheetContext);
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              responsive.horizontalPadding,
              responsive.scaled(8),
              responsive.horizontalPadding,
              responsive.scaled(14),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pickup Location',
                  style: TextStyle(
                    fontSize: responsive.scaled(17),
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                SizedBox(height: responsive.scaled(8)),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.my_location_outlined,
                    color: Color(0xFFC89200),
                  ),
                  title: const Text(
                    'Use Current Location',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text('Auto detect your current address'),
                  onTap: () => Navigator.pop(sheetContext, 'current'),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.place_outlined,
                    color: Color(0xFF334155),
                  ),
                  title: const Text(
                    'Choose Location',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text('Search and pick your own location'),
                  onTap: () => Navigator.pop(sheetContext, 'manual'),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted || selectedOption == null) return;
    if (selectedOption == 'current') {
      await _useCurrentLocationAsPickup();
      return;
    }
    await _openManualLocationChooser(isPickup: true);
  }

  Future<void> _useCurrentLocationAsPickup() async {
    try {
      final currentLocation = await CabLocationService.getCurrentLocation();
      if (!mounted) return;
      final address = (currentLocation['address'] as String?)?.trim();
      const fallback = 'Current Location, Delhi';
      setState(() => _pickupLocation =
          (address == null || address.isEmpty) ? fallback : address);
      _showInfo('Pickup location set to current location.');
    } catch (_) {
      if (!mounted) return;
      _showInfo('Unable to fetch current location right now.');
    }
  }

  Future<void> _openManualLocationChooser({required bool isPickup}) async {
    final title = isPickup ? 'Choose Pickup Location' : 'Choose Drop Location';
    final current = isPickup ? _pickupLocation : _dropLocation;
    final queryController = TextEditingController();
    try {
      final selectedLocation = await showModalBottomSheet<String>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        backgroundColor: Colors.white,
        builder: (sheetContext) {
          final responsive = CabResponsiveUtils.of(sheetContext);
          return StatefulBuilder(
            builder: (context, setBottomState) {
              final query = queryController.text.trim();
              final filtered = CabLocationService.searchLocations(query);
              final shouldShowSuggestions = query.length >= 2;

              return SafeArea(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    responsive.horizontalPadding,
                    responsive.scaled(8),
                    responsive.horizontalPadding,
                    responsive.scaled(14) +
                        MediaQuery.of(context).viewInsets.bottom,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: responsive.scaled(17),
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF0F172A),
                        ),
                      ),
                      SizedBox(height: responsive.scaled(8)),
                      if (isPickup) ...[
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(
                            Icons.my_location_outlined,
                            color: Color(0xFFC89200),
                          ),
                          title: const Text(
                            'Use Current Location',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: const Text(
                            'Auto detect your pickup address',
                          ),
                          onTap: () =>
                              Navigator.pop(sheetContext, '__current__'),
                        ),
                        const Divider(height: 1),
                        SizedBox(height: responsive.scaled(8)),
                      ],
                      TextField(
                        controller: queryController,
                        onChanged: (_) => setBottomState(() {}),
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.search),
                          hintText: 'Search location',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      SizedBox(height: responsive.scaled(8)),
                      SizedBox(
                        height: responsive.scaled(220),
                        child: !shouldShowSuggestions
                            ? const Center(
                                child: Text(
                                  'Type at least 2 letters to see city suggestions.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Color(0xFF64748B),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              )
                            : filtered.isEmpty
                                ? const Center(
                                    child: Text(
                                      'No matching city found.',
                                      style: TextStyle(
                                        color: Color(0xFF64748B),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  )
                                : ListView.separated(
                                    shrinkWrap: true,
                                    itemCount: filtered.length,
                                    separatorBuilder: (_, __) =>
                                        const Divider(height: 1),
                                    itemBuilder: (_, index) {
                                      final location = filtered[index];
                                      return ListTile(
                                        contentPadding: EdgeInsets.zero,
                                        title: Text(
                                          location,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        trailing: location == current
                                            ? const Icon(
                                                Icons.check_circle,
                                                color: Color(0xFFC89200),
                                              )
                                            : null,
                                        onTap: () => Navigator.pop(
                                          sheetContext,
                                          location,
                                        ),
                                      );
                                    },
                                  ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      );

      if (!mounted || selectedLocation == null) return;
      if (selectedLocation == '__current__') {
        await _useCurrentLocationAsPickup();
        return;
      }
      setState(() {
        if (isPickup) {
          _pickupLocation = selectedLocation;
        } else {
          _dropLocation = selectedLocation;
        }
      });
    } finally {
      queryController.dispose();
    }
  }

  void _swapPickupAndDropLocations() {
    setState(() {
      final temp = _pickupLocation;
      _pickupLocation = _dropLocation;
      _dropLocation = temp;
    });
  }

  Future<void> _pickDateAndTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365 * 2)),
      initialDate: _journeyDate.isBefore(now) ? now : _journeyDate,
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: _pickupTime,
    );

    setState(() {
      _journeyDate = date;
      if (time != null) _pickupTime = time;
    });
  }

  void _onRideTapped(int index) {
    setState(() => _selectedRideIndex = index);
    final ride = _rideOptions[index];

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CabBookingDetailsScreen(
          pickupLocation: _pickupLocation,
          dropLocation: _dropLocation,
          carTitle: 'Selected ${ride.name}',
          carImagePath: ride.imagePath,
          tripDate: _journeyDate,
          tripTime: _pickupTime,
          totalFare: _extractFareValue(ride.fare),
          seatsAndAc: ride.details.replaceAll('Seater', 'Seats'),
        ),
      ),
    );
  }

  void _showRideOptions() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final resultsContext = _rideResultsKey.currentContext;
      if (resultsContext == null) return;

      Scrollable.ensureVisible(
        resultsContext,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
        alignment: 0.02,
      );
    });
  }

  void _showOffersSheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (sheetContext) {
        final responsive = CabResponsiveUtils.of(sheetContext);
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              responsive.horizontalPadding,
              responsive.scaled(8),
              responsive.horizontalPadding,
              responsive.scaled(14),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Available Offers',
                  style: TextStyle(
                    fontSize: responsive.scaled(18),
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                SizedBox(height: responsive.scaled(10)),
                ...const [
                  {'code': 'CAB20', 'detail': '20% off on your first booking'},
                  {'code': 'AIRPORT15', 'detail': '15% off on airport rides'},
                  {'code': 'WEEKEND10', 'detail': '10% off on weekend travel'},
                ].map(
                  (offer) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.local_offer_outlined,
                      color: Color(0xFFC89200),
                    ),
                    title: Text(
                      offer['code'] ?? '',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(offer['detail'] ?? ''),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      _showInfo('${offer['code'] ?? 'Offer'} selected.');
                    },
                  ),
                ),
                SizedBox(height: responsive.scaled(8)),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      _showInfo('Offer code copied. Apply it at checkout.');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFC89200),
                      foregroundColor: Colors.white,
                      elevation: 0,
                    ),
                    child: const Text('Apply Best Offer'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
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

  int _extractFareValue(String fareText) {
    final digits = fareText.replaceAll(RegExp('[^0-9]'), '');
    return int.tryParse(digits) ?? 0;
  }
}

class _RideInfo {
  const _RideInfo({
    required this.name,
    required this.details,
    required this.passengers,
    required this.bags,
    required this.fare,
    required this.imagePath,
  });

  final String name;
  final String details;
  final int passengers;
  final int bags;
  final String fare;
  final String imagePath;
}

class _BenefitItem {
  const _BenefitItem({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;
}
