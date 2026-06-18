import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cognexiai_safar/features/holiday/theme/holiday_app_theme.dart';
import 'package:cognexiai_safar/features/holiday/utils/holiday_responsive_utils.dart';
import 'package:cognexiai_safar/features/holiday/screens/holiday_hourly_rental_results_screen.dart';
import 'package:cognexiai_safar/features/holiday/services/holiday_location_service.dart';

class HolidaySearchScreen extends StatefulWidget {
  const HolidaySearchScreen({super.key});

  @override
  State<HolidaySearchScreen> createState() => _HolidaySearchScreenState();
}

enum _ServiceType { outstation, airport, hourlyRentals }

class _HolidaySearchScreenState extends State<HolidaySearchScreen> {
  _ServiceType _selectedService = _ServiceType.hourlyRentals;
  bool _returnToPickup = false;
  late DateTime _tripStartDate;
  TimeOfDay _tripStartTime = const TimeOfDay(hour: 10, minute: 0);
  String _pickupLocation = 'From';
  String _dropLocation = 'To';
  String _selectedPackage = '2 Hrs 20 Kms';
  late final PageController _offersPageController;
  int _activeOfferIndex = 0;

  static const List<_OfferBanner> _offers = [
    _OfferBanner(
      badgeText: 'OFFERS',
      topCaption: 'SAVE ON SUMMER TRIPS',
      title: 'Grab Up to 40% OFF*',
      subtitle: 'on Packages, Flights, Stays, Buses, Holidays, Trains & More',
      ctaText: 'BOOK NOW',
      imagePath: 'assets/holiday/images/offers/smiley-man-city-holding-mobile.jpg',
      gradientStart: Color(0xFFC89200),
      gradientEnd: Color(0xFF7A5900),
      accentColor: Color(0xFFE0B64F),
    ),
    _OfferBanner(
      badgeText: 'LIMITED TIME',
      topCaption: 'FOR YOUR NEXT 3 RIDES',
      title: 'Grab Last-minute Deals',
      subtitle: 'Save more on Holidays and airport transfers',
      ctaText: 'EXPLORE',
      imagePath: 'assets/holiday/images/offers/smiley-man-city-holding-mobile.jpg',
      gradientStart: Color(0xFFC89200),
      gradientEnd: Color(0xFF8B6500),
      accentColor: Color(0xFFF8EFD8),
    ),
    _OfferBanner(
      badgeText: 'WEEKEND SPECIAL',
      topCaption: 'CITY GETAWAY PICKS',
      title: 'Flat 20% OFF on Rentals',
      subtitle: 'Long drives made easy with all-inclusive pricing',
      ctaText: 'BOOK TRIP',
      imagePath: 'assets/holiday/images/offers/smiley-man-city-holding-mobile.jpg',
      gradientStart: Color(0xFF8B6500),
      gradientEnd: Color(0xFF7A5900),
      accentColor: Color(0xFFECC675),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _offersPageController = PageController(viewportFraction: 0.9);
    final now = DateTime.now();
    _tripStartDate =
        DateTime(now.year, now.month, now.day).add(const Duration(days: 1));
  }

  @override
  void dispose() {
    _offersPageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final responsive = HolidayResponsiveUtils.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final horizontalPadding = responsive.horizontalPadding;
    final headingSize = width < 360 ? 40.0 : (width < 420 ? 46.0 : 52.0);
    final sectionSpace = responsive.scaled(14);

    return Scaffold(
      backgroundColor: HolidayAppTheme.pageBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF111111),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, size: 30),
          onPressed: () => Navigator.maybePop(context),
        ),
        titleSpacing: 4,
        title: const Text(
          'Holiday Search',
          style: TextStyle(
            fontSize: 44 * 0.45,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: responsive.contentMaxWidth),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeroBanner(horizontalPadding, headingSize),
                  _buildCoverageStrip(horizontalPadding),
                  SizedBox(height: sectionSpace + 2),
                  _buildServiceTabs(horizontalPadding),
                  SizedBox(height: sectionSpace),
                  _buildAddressCard(
                    horizontalPadding: horizontalPadding,
                    label: 'PICK UP ADDRESS',
                    value: _pickupLocation,
                    startFilled: true,
                    onTap: () => _openLocationPicker(isPickup: true),
                  ),
                  SizedBox(height: responsive.scaled(12)),
                  _buildAddressCard(
                    horizontalPadding: horizontalPadding,
                    label: 'DROP ADDRESS (OPTIONAL)',
                    value: _dropLocation,
                    startFilled: false,
                    onTap: () => _openLocationPicker(isPickup: false),
                  ),
                  SizedBox(height: responsive.scaled(12)),
                  _buildReturnToPickupCheckbox(horizontalPadding),
                  SizedBox(height: responsive.scaled(12)),
                  _buildTripStartCard(horizontalPadding),
                  SizedBox(height: responsive.scaled(12)),
                  _buildPackageCard(horizontalPadding),
                  SizedBox(height: sectionSpace),
                  _buildSearchButton(horizontalPadding),
                  SizedBox(height: responsive.scaled(18)),
                  _buildOffersSection(horizontalPadding),
                  _buildTrustBanner(horizontalPadding),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      responsive.scaled(18),
                      horizontalPadding,
                      responsive.scaled(12),
                    ),
                    child: const Text(
                      "What's New",
                      style: TextStyle(
                        fontSize: 42 * 0.45,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF101010),
                      ),
                    ),
                  ),
                  _buildWhatsNewCards(horizontalPadding),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroBanner(double horizontalPadding, double headingSize) =>
      Container(
        width: double.infinity,
        padding:
            EdgeInsets.fromLTRB(horizontalPadding, 22, horizontalPadding, 24),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xFF8B6500), Color(0xFF7A5900)],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Guaranteed On-time Holidays!',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: headingSize * 0.85,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Trusted Drivers  |  Clean Holidays  |  On-Time Pickup',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.94),
                fontSize: 17,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'How do we ensure this? Learn more...',
              style: TextStyle(
                color: Color(0xFFC89200),
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );

  Widget _buildCoverageStrip(double horizontalPadding) => Container(
        width: double.infinity,
        color: const Color(0xFF7A5900),
        padding:
            EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 14),
        child: Text(
          'Covering 70+ cities for local travel needs within city limits',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.94),
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      );

  Widget _buildServiceTabs(double horizontalPadding) {
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 360;
    final tabFontSize = isCompact ? 14.5 : 17.0;
    final tabPadding = isCompact ? 12.0 : 15.0;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: horizontalPadding),
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD0D0D0)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildTabItem(
              label: 'Outstation',
              fontSize: tabFontSize,
              verticalPadding: tabPadding,
              isSelected: _selectedService == _ServiceType.outstation,
              onTap: () =>
                  setState(() => _selectedService = _ServiceType.outstation),
            ),
          ),
          Expanded(
            child: _buildTabItem(
              label: 'Airport',
              fontSize: tabFontSize,
              verticalPadding: tabPadding,
              isSelected: _selectedService == _ServiceType.airport,
              onTap: () =>
                  setState(() => _selectedService = _ServiceType.airport),
            ),
          ),
          Expanded(
            child: _buildTabItem(
              label: 'Hourly Rentals',
              fontSize: tabFontSize,
              verticalPadding: tabPadding,
              isSelected: _selectedService == _ServiceType.hourlyRentals,
              onTap: () => setState(
                () => _selectedService = _ServiceType.hourlyRentals,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabItem({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    required double fontSize,
    required double verticalPadding,
  }) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: verticalPadding),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: isSelected
                ? Border.all(color: const Color(0xFFC89200), width: 2)
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected
                  ? const Color(0xFFC89200)
                  : const Color(0xFF555555),
            ),
          ),
        ),
      );

  Widget _buildAddressCard({
    required double horizontalPadding,
    required String label,
    required String value,
    required bool startFilled,
    required VoidCallback onTap,
  }) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: horizontalPadding),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFFFF),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFDDDDDD)),
          ),
          child: Row(
            children: [
              _RouteStopIcon(startFilled: startFilled),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF6E6E6E),
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w600,
                        color: value == 'From' || value == 'To'
                            ? const Color(0xFF888888)
                            : const Color(0xFF222222),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.keyboard_arrow_down_rounded,
                  color: Color(0xFF7A7A7A), size: 26),
            ],
          ),
        ),
      );

  Widget _buildReturnToPickupCheckbox(double horizontalPadding) => Padding(
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
        child: Row(
          children: [
            SizedBox(
              width: 28,
              height: 28,
              child: Checkbox(
                value: _returnToPickup,
                onChanged: (value) =>
                    setState(() => _returnToPickup = value ?? false),
                side: const BorderSide(color: Color(0xFFD8D8D8), width: 2),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5)),
                activeColor: const Color(0xFFC89200),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
              ),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Text(
                'I want to return to the pickup location',
                style: TextStyle(
                  fontSize: 18 * 0.92,
                  color: Color(0xFF666666),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      );

  Widget _buildTripStartCard(double horizontalPadding) {
    final weekday = DateFormat('EEE').format(_tripStartDate);
    final monthAndDay = DateFormat('dd MMM').format(_tripStartDate);
    final year = DateFormat('yyyy').format(_tripStartDate);

    return InkWell(
      onTap: _pickDateAndTime,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: horizontalPadding),
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFFFF),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFDDDDDD)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(left: 52),
              child: Text(
                'TRIP START',
                style: TextStyle(
                  fontSize: 18 * 0.9,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF626262),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Icon(Icons.calendar_month_outlined,
                      size: 30, color: Color(0xFF9A9A9A)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: '$weekday ',
                              style: const TextStyle(
                                color: Color(0xFF3E3E3E),
                                fontWeight: FontWeight.w600,
                                fontSize: 18 * 0.95,
                              ),
                            ),
                            TextSpan(
                              text: '$monthAndDay ',
                              style: const TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.w800,
                                fontSize: 20,
                              ),
                            ),
                            TextSpan(
                              text: year,
                              style: const TextStyle(
                                color: Color(0xFF444444),
                                fontWeight: FontWeight.w500,
                                fontSize: 18 * 0.95,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _tripStartTime.format(context),
                        style: const TextStyle(
                          color: Color(0xFF3A3A3A),
                          fontWeight: FontWeight.w500,
                          fontSize: 18 * 0.95,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPackageCard(double horizontalPadding) => InkWell(
        onTap: _showPackagePicker,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: horizontalPadding),
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 12),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFFFF),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFDDDDDD)),
          ),
          child: Column(
            children: [
              const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: Icon(Icons.schedule,
                        size: 30, color: Color(0xFF9A9A9A)),
                  ),
                  SizedBox(width: 14),
                  Text(
                    'SELECT PACKAGE',
                    style: TextStyle(
                      fontSize: 18 * 0.9,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF626262),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const SizedBox(width: 44),
                  Expanded(
                    child: Text(
                      _selectedPackage,
                      style: const TextStyle(
                        fontSize: 39 * 0.45,
                        fontWeight: FontWeight.w800,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );

  Widget _buildSearchButton(double horizontalPadding) {
    final width = MediaQuery.sizeOf(context).width;
    final buttonHeight = width < 360 ? 66.0 : 74.0;
    return Container(
      margin: EdgeInsets.symmetric(horizontal: horizontalPadding),
      height: buttonHeight,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFFDBA92C), Color(0xFFC89200)],
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => HolidayHourlyRentalResultsScreen(
                tripDate: _tripStartDate,
                tripTime: _tripStartTime,
                locationText: _pickupLocation == 'From'
                    ? 'Ghansoli, Navi Mumbai, Maharashtra, India'
                    : _pickupLocation,
              ),
            ),
          ),
          child: const Center(
            child: Text(
              'SEARCH',
              style: TextStyle(
                color: Colors.white,
                fontSize: 47 * 0.45,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOffersSection(double horizontalPadding) {
    final width = MediaQuery.sizeOf(context).width;
    final offersHeight = (width * 0.64).clamp(220.0, 258.0);
    return Container(
      width: double.infinity,
      color: const Color(0xFFFFFFFF),
      padding: const EdgeInsets.only(top: 18, bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            child: const Text(
              'Offers',
              style: TextStyle(
                fontSize: 42 * 0.45,
                fontWeight: FontWeight.w800,
                color: Color(0xFF111111),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: offersHeight,
            child: PageView.builder(
              controller: _offersPageController,
              padEnds: false,
              itemCount: _offers.length,
              onPageChanged: (index) =>
                  setState(() => _activeOfferIndex = index),
              itemBuilder: (context, index) => _buildOfferCard(
                offer: _offers[index],
                horizontalPadding: horizontalPadding,
                isActive: _activeOfferIndex == index,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              _offers.length,
              (index) => AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                height: 7,
                width: _activeOfferIndex == index ? 20 : 7,
                decoration: BoxDecoration(
                  color: _activeOfferIndex == index
                      ? const Color(0xFFC89200)
                      : const Color(0xFFBFC3CC),
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOfferCard({
    required _OfferBanner offer,
    required double horizontalPadding,
    required bool isActive,
  }) =>
      AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        margin: EdgeInsets.fromLTRB(
            horizontalPadding, isActive ? 4 : 10, 14, isActive ? 4 : 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Container(
            color: Colors.white,
            child: Column(
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        offer.imagePath,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [offer.gradientStart, offer.gradientEnd],
                            ),
                          ),
                        ),
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.12),
                              Colors.black.withValues(alpha: 0.58),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                        child: Stack(
                          children: [
                            Positioned(
                              right: -26,
                              top: -34,
                              child: Container(
                                width: 128,
                                height: 128,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withValues(alpha: 0.1),
                                ),
                              ),
                            ),
                            Positioned(
                              left: -16,
                              bottom: -24,
                              child: Container(
                                width: 104,
                                height: 104,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color:
                                      offer.accentColor.withValues(alpha: 0.3),
                                ),
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 5),
                                      decoration: BoxDecoration(
                                        color: offer.accentColor
                                            .withValues(alpha: 0.22),
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      child: Text(
                                        offer.topCaption,
                                        style: TextStyle(
                                          color: offer.accentColor,
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 5),
                                      decoration: BoxDecoration(
                                        color:
                                            Colors.white.withValues(alpha: 0.9),
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      child: Text(
                                        offer.badgeText,
                                        style: const TextStyle(
                                          color: Color(0xFF1A1A1A),
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const Spacer(),
                                Text(
                                  offer.title,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 30 * 0.45,
                                    fontWeight: FontWeight.w800,
                                    height: 1.1,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  offer.subtitle,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.94),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    height: 1.2,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 56,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          offer.ctaText,
                          style: const TextStyle(
                            color: Color(0xFFC89200),
                            fontSize: 19 * 0.9,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: Color(0xFFC89200),
                          size: 28,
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

  Widget _buildTrustBanner(double horizontalPadding) => Container(
        width: double.infinity,
        color: const Color(0xFFFCF8EA),
        padding:
            EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Text(
              '32,000+',
              style: TextStyle(
                fontSize: 64 * 0.45,
                fontWeight: FontWeight.w800,
                color: Color(0xFF8B6500),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: RichText(
                text: const TextSpan(
                  style: TextStyle(
                    color: Color(0xFF303030),
                    fontSize: 20 * 0.85,
                    fontWeight: FontWeight.w500,
                  ),
                  children: [
                    TextSpan(text: 'Customers trusted us with their\nlocal '),
                    TextSpan(
                      text: 'Hourly rental trips',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );

  Widget _buildWhatsNewCards(double horizontalPadding) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final cardWidth = (screenWidth * 0.62).clamp(210.0, 250.0);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.fromLTRB(horizontalPadding, 0, horizontalPadding, 18),
      child: Row(
        children: [
          _buildNewsCard(
            title: 'Pre-book International\nAirport Holidays',
            subtitle: 'Get guaranteed airport Holidays',
            icon: Icons.local_taxi,
            iconBackground: const Color(0xFFC89200),
            cardBackground: Colors.white,
            cardWidth: cardWidth,
          ),
          const SizedBox(width: 14),
          _buildNewsCard(
            title: 'Make Your Rides\nAffordable',
            subtitle: 'With Book Now, Pay Later',
            icon: Icons.people_alt_outlined,
            iconBackground: const Color(0xFFC89200),
            cardBackground: Colors.white,
            cardWidth: cardWidth,
          ),
        ],
      ),
    );
  }

  Widget _buildNewsCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconBackground,
    required Color cardBackground,
    required double cardWidth,
  }) =>
      Container(
        width: cardWidth,
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          color: cardBackground,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: cardWidth < 225 ? 64 : 74,
              height: cardWidth < 225 ? 64 : 74,
              decoration: BoxDecoration(
                color: iconBackground.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(icon,
                  color: iconBackground, size: cardWidth < 225 ? 28 : 34),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: cardWidth < 225 ? 15.5 : 19 * 0.9,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF131313),
                      height: 1.12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: cardWidth < 225 ? 13.5 : 15,
                      color: const Color(0xFF3F3F3F),
                      fontWeight: FontWeight.w500,
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  Future<void> _pickDateAndTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _tripStartDate.isBefore(now) ? now : _tripStartDate,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365 * 5)),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: _tripStartTime,
    );
    if (time == null) {
      setState(() => _tripStartDate = date);
      return;
    }

    setState(() {
      _tripStartDate = date;
      _tripStartTime = time;
    });
  }

  Future<void> _openLocationPicker({required bool isPickup}) async {
    final selection = await showDialog<_LocationSelection>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.22),
      builder: (_) => _LocationPickerDialog(
        initialTab: isPickup ? _LocationTab.from : _LocationTab.to,
        pickupLocation: _pickupLocation,
        dropLocation: _dropLocation,
      ),
    );

    if (selection == null || !mounted) return;
    setState(() {
      _pickupLocation = selection.pickupLocation;
      _dropLocation = selection.dropLocation;
    });
  }

  Future<void> _showPackagePicker() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Select Package',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF111111),
                ),
              ),
              const SizedBox(height: 10),
              ...const [
                '2 Hrs 20 Kms',
                '4 Hrs 40 Kms',
                '6 Hrs 60 Kms',
                '8 Hrs 80 Kms',
              ].map(
                (package) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    package == _selectedPackage
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: package == _selectedPackage
                        ? const Color(0xFFC89200)
                        : const Color(0xFF9AA0A6),
                  ),
                  title: Text(
                    package,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  onTap: () => Navigator.pop(sheetContext, package),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (selected == null || !mounted || selected == _selectedPackage) return;
    setState(() => _selectedPackage = selected);

    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Package selected: $selected'),
          duration: const Duration(seconds: 2),
        ),
      );
  }
}

class _OfferBanner {
  const _OfferBanner({
    required this.badgeText,
    required this.topCaption,
    required this.title,
    required this.subtitle,
    required this.ctaText,
    required this.imagePath,
    required this.gradientStart,
    required this.gradientEnd,
    required this.accentColor,
  });

  final String badgeText;
  final String topCaption;
  final String title;
  final String subtitle;
  final String ctaText;
  final String imagePath;
  final Color gradientStart;
  final Color gradientEnd;
  final Color accentColor;
}

class _RouteStopIcon extends StatelessWidget {
  const _RouteStopIcon({required this.startFilled});

  final bool startFilled;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _dot(isFilled: startFilled),
          Container(width: 16, height: 2, color: const Color(0xFF7A7A7A)),
          _dot(isFilled: !startFilled),
        ],
      );

  Widget _dot({required bool isFilled}) => Container(
        width: 14,
        height: 14,
        decoration: BoxDecoration(
          color: isFilled ? const Color(0xFF7A7A7A) : Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFF7A7A7A), width: 2),
        ),
      );
}

enum _LocationTab { from, to }

class _LocationSelection {
  const _LocationSelection({
    required this.pickupLocation,
    required this.dropLocation,
  });

  final String pickupLocation;
  final String dropLocation;
}

class _LocationPickerDialog extends StatefulWidget {
  const _LocationPickerDialog({
    required this.initialTab,
    required this.pickupLocation,
    required this.dropLocation,
  });

  final _LocationTab initialTab;
  final String pickupLocation;
  final String dropLocation;

  @override
  State<_LocationPickerDialog> createState() => _LocationPickerDialogState();
}

class _LocationPickerDialogState extends State<_LocationPickerDialog> {
  late _LocationTab _activeTab;
  late String _pickup;
  late String _drop;
  late TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTab;
    _pickup = widget.pickupLocation;
    _drop = widget.dropLocation;
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<String> get _filteredCities {
    return HolidayLocationService.searchLocations(_searchController.text);
  }

  void _selectCity(String city) {
    if (_activeTab == _LocationTab.from) {
      _pickup = city;
    } else {
      _drop = city;
    }
    Navigator.pop(
      context,
      _LocationSelection(
        pickupLocation: _pickup,
        dropLocation: _drop,
      ),
    );
  }

  Future<void> _useCurrentLocation() async {
    try {
      final currentLocation = await HolidayLocationService.getCurrentLocation();
      if (!mounted) return;
      final address = (currentLocation['address'] as String?)?.trim();
      _selectCity(
        address == null || address.isEmpty ? 'Current Location' : address,
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.maybeOf(context)
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Unable to fetch current location right now.'),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final hint = _activeTab == _LocationTab.from ? 'From' : 'To';
    final insetHorizontal = media.size.width < 360 ? 10.0 : 14.0;
    final insetVertical = media.size.height < 680 ? 24.0 : 52.0;
    final dialogHeight = (media.size.height * 0.72).clamp(340.0, 540.0);
    final query = _searchController.text.trim();
    final shouldShowSuggestions = query.length >= 2;
    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: Dialog(
        elevation: 2,
        insetPadding: EdgeInsets.symmetric(
            horizontal: insetHorizontal, vertical: insetVertical),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: SizedBox(
          width: double.infinity,
          height: dialogHeight,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                decoration: const BoxDecoration(
                  color: Color(0xFFFFFFFF),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
                ),
                child: Row(
                  children: [
                    _tabButton('From', _LocationTab.from),
                    _tabButton('To', _LocationTab.to),
                  ],
                ),
              ),
              Container(height: 1, color: const Color(0xFFE1E1E1)),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFFFF),
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(color: const Color(0xFFDFDFDF)),
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 10),
                      const Icon(Icons.search,
                          size: 20, color: Color(0xFF666666)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: hint,
                            hintStyle: const TextStyle(
                              color: Color(0xFF777777),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_activeTab == _LocationTab.from)
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: _useCurrentLocation,
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 9),
                      child: Row(
                        children: [
                          Icon(
                            Icons.my_location_outlined,
                            size: 20,
                            color: Color(0xFFC89200),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Use Current Location',
                              style: TextStyle(
                                color: Color(0xFF222222),
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                child: Text(
                  shouldShowSuggestions ? 'SUGGESTIONS' : 'SEARCH LOCATION',
                  style: const TextStyle(
                    color: Color(0xFF8A8A8A),
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Expanded(
                child: Scrollbar(
                  thumbVisibility: true,
                  child: !shouldShowSuggestions
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Text(
                              'Type at least 2 letters to see city suggestions.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Color(0xFF64748B),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        )
                      : _filteredCities.isEmpty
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
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 14),
                              itemCount: _filteredCities.length,
                              separatorBuilder: (_, __) => const Divider(
                                height: 1,
                                color: Color(0xFFFFFFFF),
                              ),
                              itemBuilder: (context, index) {
                                final city = _filteredCities[index];
                                return InkWell(
                                  onTap: () => _selectCity(city),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 13,
                                    ),
                                    child: Text(
                                      city,
                                      style: const TextStyle(
                                        fontSize: 24 * 0.6,
                                        color: Color(0xFF222222),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tabButton(String text, _LocationTab tab) {
    final isActive = _activeTab == tab;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() {
          _activeTab = tab;
          _searchController.clear();
        }),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isActive ? const Color(0xFFF8EFD8) : const Color(0xFFFFFFFF),
            border: Border(
              bottom: BorderSide(
                color: isActive ? const Color(0xFFE5CD90) : Colors.transparent,
                width: 1.2,
              ),
            ),
          ),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: const Color(0xFF3D3D3D),
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              fontSize: 15,
            ),
          ),
        ),
      ),
    );
  }
}
