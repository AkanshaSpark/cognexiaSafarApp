import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cognexiai_safar/features/holiday/theme/holiday_app_theme.dart';
import 'package:cognexiai_safar/features/holiday/utils/holiday_responsive_utils.dart';
import 'package:cognexiai_safar/features/holiday/screens/holiday_booking_details_screen.dart';

class HolidayHourlyRentalResultsScreen extends StatefulWidget {
  const HolidayHourlyRentalResultsScreen({
    super.key,
    required this.tripDate,
    required this.tripTime,
    this.locationText = 'Ghansoli, Navi Mumbai, Maharashtra, India',
  });

  final DateTime tripDate;
  final TimeOfDay tripTime;
  final String locationText;

  @override
  State<HolidayHourlyRentalResultsScreen> createState() =>
      _HourlyRentalResultsScreenState();
}

class _HourlyRentalResultsScreenState
    extends State<HolidayHourlyRentalResultsScreen> {
  int _selectedPackageIndex = 1;
  int _selectedHolidayIndex = 0;
  _PayMode _selectedPayMode = _PayMode.part;

  static const List<_PackageOption> _packageOptions = [
    _PackageOption(hours: 1, kms: 10),
    _PackageOption(hours: 2, kms: 20),
    _PackageOption(hours: 3, kms: 30),
    _PackageOption(hours: 4, kms: 40),
    _PackageOption(hours: 5, kms: 50),
    _PackageOption(hours: 6, kms: 60),
  ];

  static const List<_HolidayItem> _Holidays = [
    _HolidayItem(
      title: 'WagonR, Swift',
      subtitleBadge: 'new',
      seatsAndAc: '4 Seats | AC',
      basePrice: 836,
      imagePath: 'assets/holiday/images/holidayimage/wagnor.jpg',
    ),
    _HolidayItem(
      title: 'Dzire, Etios',
      subtitleBadge: '4.8/5',
      seatsAndAc: '4 Seats | AC',
      basePrice: 923,
      imagePath: 'assets/holiday/images/holidayimage/inovo.jpg',
    ),
    _HolidayItem(
      title: 'Xylo, Ertiga',
      subtitleBadge: 'new',
      seatsAndAc: '6 Seats | AC',
      basePrice: 1125,
      imagePath: 'assets/holiday/images/holidayimage/xuv.jpg',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final responsive = HolidayResponsiveUtils.of(context);
    final horizontalPadding = responsive.horizontalPadding;
    final selectedPackage = _packageOptions[_selectedPackageIndex];

    return Scaffold(
      backgroundColor: HolidayAppTheme.pageBackground,
      bottomNavigationBar: _buildBottomPayBar(),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: responsive.contentMaxWidth),
            child: Column(
              children: [
                SizedBox(height: responsive.scaled(14)),
                _buildTopTripCard(horizontalPadding),
                SizedBox(height: responsive.scaled(14)),
                _buildPackageTabs(responsive),
                SizedBox(height: responsive.scaled(10)),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(horizontalPadding, 0,
                        horizontalPadding, responsive.scaled(20)),
                    children: [
                      _buildBenefitsSection(),
                      SizedBox(height: responsive.scaled(14)),
                      Text(
                        'Package includes ${selectedPackage.kms} kms & ${selectedPackage.hours} hr(s) of travel to any drop point within city limits.',
                        style: const TextStyle(
                          color: Color(0xFF383838),
                          fontSize: 15.5,
                          fontWeight: FontWeight.w500,
                          height: 1.35,
                        ),
                      ),
                      SizedBox(height: responsive.scaled(14)),
                      _buildHolidayCard(
                        _Holidays[0],
                        _priceFor(_Holidays[0].basePrice),
                        selected: _selectedHolidayIndex == 0,
                        onTap: () => _selectHolidayAndContinue(0),
                      ),
                      SizedBox(height: responsive.scaled(10)),
                      _buildHolidayCard(
                        _Holidays[1],
                        _priceFor(_Holidays[1].basePrice),
                        selected: _selectedHolidayIndex == 1,
                        onTap: () => _selectHolidayAndContinue(1),
                      ),
                      SizedBox(height: responsive.scaled(12)),
                      _buildCouponCard(),
                      SizedBox(height: responsive.scaled(12)),
                      _buildHolidayCard(
                        _Holidays[2],
                        _priceFor(_Holidays[2].basePrice),
                        selected: _selectedHolidayIndex == 2,
                        onTap: () => _selectHolidayAndContinue(2),
                      ),
                      SizedBox(height: responsive.scaled(24)),
                      _buildReviewRideSection(selectedPackage),
                      SizedBox(height: responsive.scaled(18)),
                      _buildInclusionExclusionCard(),
                      SizedBox(height: responsive.scaled(24)),
                      _buildCouponAndOffersSection(),
                      SizedBox(height: responsive.scaled(130)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _selectHolidayAndContinue(int index) {
    setState(() => _selectedHolidayIndex = index);
    _openRideDetails(_Holidays[index]);
  }

  void _openSelectedHolidayDetails() {
    _openRideDetails(_Holidays[_selectedHolidayIndex]);
  }

  void _showTapFeedback(String label) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$label tapped'),
          duration: const Duration(seconds: 1),
        ),
      );
  }

  void _showPaymentInfo() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => const Padding(
        padding: EdgeInsets.fromLTRB(18, 8, 18, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Payment Info',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Part Pay secures your booking with an advance amount. Full Pay settles the complete fare now.',
              style: TextStyle(
                fontSize: 14,
                height: 1.35,
                color: Color(0xFF444444),
              ),
            ),
          ],
        ),
      ),
    );
  }

  int _priceFor(int basePrice) {
    const multipliers = [0, 0, 80, 160, 250, 340];
    return basePrice + multipliers[_selectedPackageIndex];
  }

  void _openRideDetails(_HolidayItem Holiday) {
    final estimatedFare = _priceFor(Holiday.basePrice) + 95;
    final rideName = Holiday.title.split(',').first.trim();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HolidayBookingDetailsScreen(
          pickupLocation: widget.locationText,
          dropLocation: 'Destination Drop',
          carTitle: rideName,
          carImagePath: Holiday.imagePath,
          tripDate: widget.tripDate,
          tripTime: widget.tripTime,
          totalFare: estimatedFare,
          seatsAndAc: Holiday.seatsAndAc,
        ),
      ),
    );
  }

  Widget _buildTopTripCard(double horizontalPadding) {
    final date = DateFormat('d MMM').format(widget.tripDate);
    final dateLine = '$date, ${widget.tripTime.format(context)}';

    return Container(
      margin: EdgeInsets.symmetric(horizontal: horizontalPadding),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFDDDDDD)),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: () => Navigator.maybePop(context),
            borderRadius: BorderRadius.circular(20),
            child: const Padding(
              padding: EdgeInsets.all(2),
              child: Icon(Icons.arrow_back, size: 34, color: Color(0xFF555555)),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.locationText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 23 * 0.72,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111111),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  dateLine,
                  style: const TextStyle(
                    fontSize: 18,
                    color: Color(0xFF666666),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          InkWell(
            onTap: () => _showTapFeedback('Trip details edit'),
            borderRadius: BorderRadius.circular(10),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.edit, color: Color(0xFFC89200), size: 30),
                  SizedBox(height: 2),
                  Text(
                    'Edit',
                    style: TextStyle(
                      color: Color(0xFFC89200),
                      fontSize: 20 * 0.72,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPackageTabs(HolidayResponsiveUtils responsive) => SizedBox(
        height: 72,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: _packageOptions.length,
          separatorBuilder: (_, __) => const VerticalDivider(
            width: 1,
            thickness: 1,
            color: Color(0xFFE1E1E1),
          ),
          itemBuilder: (context, index) {
            final option = _packageOptions[index];
            final isSelected = index == _selectedPackageIndex;
            return InkWell(
              onTap: () => setState(() => _selectedPackageIndex = index),
              child: Container(
                width: responsive.isSmallPhone
                    ? 96
                    : (responsive.isTablet ? 124 : 112),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFFC89200) : Colors.white,
                  borderRadius: isSelected
                      ? const BorderRadius.only(
                          topLeft: Radius.circular(16),
                          topRight: Radius.circular(16),
                        )
                      : null,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${option.hours} Hrs',
                      style: TextStyle(
                        color:
                            isSelected ? Colors.white : const Color(0xFF333333),
                        fontSize: 22 * 0.72,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${option.kms} Kms',
                      style: TextStyle(
                        color:
                            isSelected ? Colors.white : const Color(0xFF8A8A8A),
                        fontSize: 18 * 0.72,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );

  Widget _buildBenefitsSection() => Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
        color: const Color(0xFFFCF8EA),
        child: Column(
          children: [
            Row(
              children: [
                const Expanded(
                    child: Divider(color: Color(0xFFE5CD90), thickness: 1.3)),
                const SizedBox(width: 10),
                const Text(
                  'Hourly Rentals',
                  style: TextStyle(
                    fontSize: 45 * 0.45,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF4E4E5A),
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: () => _showTapFeedback('Hourly rentals info'),
                  borderRadius: BorderRadius.circular(16),
                  child: const Padding(
                    padding: EdgeInsets.all(2),
                    child: Icon(Icons.info_outline, color: Color(0xFF72727E)),
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                    child: Divider(color: Color(0xFFE5CD90), thickness: 1.3)),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () =>
                        _showTapFeedback('Verified professional drivers'),
                    borderRadius: BorderRadius.circular(12),
                    child: const _BenefitItem(
                      icon: Icons.badge_outlined,
                      text: 'Verified &\nProfessional\nDrivers',
                    ),
                  ),
                ),
                Expanded(
                  child: InkWell(
                    onTap: () => _showTapFeedback('No hidden charges'),
                    borderRadius: BorderRadius.circular(12),
                    child: const _BenefitItem(
                      icon: Icons.local_offer_outlined,
                      text: 'No Hidden\nCharges',
                    ),
                  ),
                ),
                Expanded(
                  child: InkWell(
                    onTap: () => _showTapFeedback('One Holiday for all errands'),
                    borderRadius: BorderRadius.circular(12),
                    child: const _BenefitItem(
                      icon: Icons.place_outlined,
                      text: 'One Holiday for All\nErrands',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );

  Widget _buildHolidayCard(
    _HolidayItem Holiday,
    int price, {
    bool selected = false,
    VoidCallback? onTap,
  }) {
    final isRating = Holiday.subtitleBadge.contains('/');
    const taxesText = '+ Rs.95 (Taxes & Charges)';
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color:
                  selected ? const Color(0xFFC89200) : const Color(0xFFDDDDDD),
              width: selected ? 1.4 : 1,
            ),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isCompact = constraints.maxWidth < 340;
              final vehicleImage = Container(
                width: 84,
                decoration: BoxDecoration(
                  color: const Color(0xFFFCF8EA),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Column(
                  children: [
                    SizedBox(height: 10),
                    Icon(Icons.directions_car_filled_outlined,
                        size: 46, color: Color(0xFF8B6500)),
                    SizedBox(height: 8),
                    ColoredBox(
                      color: Color(0xFFF8EFD8),
                      child: SizedBox(
                        width: double.infinity,
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 6),
                          child: Text(
                            'CNG',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xFFC89200),
                              fontSize: 19 * 0.72,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );

              final details = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    Holiday.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 38 * 0.45,
                      color: Color(0xFF111111),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Text(
                        'or similar',
                        style: TextStyle(
                          fontSize: 20 * 0.72,
                          color: Color(0xFF676767),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: isRating
                              ? const Color(0xFFC89200)
                              : const Color(0xFFC89200),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          Holiday.subtitleBadge,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 19 * 0.72,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    Holiday.seatsAndAc,
                    style: const TextStyle(
                      fontSize: 20 * 0.72,
                      color: Color(0xFF333333),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              );

              final priceBlock = Column(
                crossAxisAlignment: isCompact
                    ? CrossAxisAlignment.start
                    : CrossAxisAlignment.end,
                children: [
                  Text(
                    'Rs. $price',
                    style: const TextStyle(
                      fontSize: 40 * 0.45,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF111111),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    taxesText,
                    maxLines: isCompact ? 2 : 3,
                    overflow: TextOverflow.ellipsis,
                    textAlign: isCompact ? TextAlign.left : TextAlign.right,
                    style: const TextStyle(
                      color: Color(0xFF666666),
                      fontSize: 16 * 0.72,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              );

              if (isCompact) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        vehicleImage,
                        const SizedBox(width: 12),
                        Expanded(child: details),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: priceBlock,
                    ),
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  vehicleImage,
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 5,
                    child: details,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    flex: 4,
                    child: priceBlock,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildCouponCard() => Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showTapFeedback('Coupon offer'),
          borderRadius: BorderRadius.circular(22),
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(
                colors: [Color(0xFFF8EFD8), Color(0xFFF8EFD8)],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Up to Rs. 200 off for you',
                        style: TextStyle(
                          fontSize: 43 * 0.45,
                          color: Color(0xFF8B6500),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Use coupon code: MMTRENTAL',
                        style: TextStyle(
                          fontSize: 21 * 0.72,
                          color: Color(0xFF8B6500),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Multi-stop rides, no surprises!',
                        style: TextStyle(
                          fontSize: 20 * 0.67,
                          color: Color(0xFF8B6500),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: const Color(0xFFC89200),
                    borderRadius: BorderRadius.circular(29),
                  ),
                  child:
                      const Icon(Icons.percent, color: Colors.white, size: 36),
                ),
              ],
            ),
          ),
        ),
      );

  Widget _buildReviewRideSection(_PackageOption selectedPackage) {
    final dateLine =
        '${DateFormat('d MMM').format(widget.tripDate)}, ${widget.tripTime.format(context)}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            InkWell(
              onTap: () => Navigator.maybePop(context),
              borderRadius: BorderRadius.circular(20),
              child: const Padding(
                padding: EdgeInsets.all(2),
                child:
                    Icon(Icons.arrow_back, size: 34, color: Color(0xFF5C5C5C)),
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'Review Your Ride',
              style: TextStyle(
                fontSize: 46 * 0.45,
                fontWeight: FontWeight.w800,
                color: Color(0xFF101010),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _openSelectedHolidayDetails,
            borderRadius: BorderRadius.circular(18),
            child: Ink(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8EFD8),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.locationText,
                    style: const TextStyle(
                      fontSize: 22 * 0.72,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF101010),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.route_outlined,
                          size: 22, color: Color(0xFF6D6D6D)),
                      const SizedBox(width: 4),
                      Text(
                        '${selectedPackage.kms} Kms | ${selectedPackage.hours} Hrs',
                        style: const TextStyle(
                          fontSize: 19 * 0.72,
                          color: Color(0xFF4F4F4F),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Icon(Icons.calendar_month_outlined,
                          size: 22, color: Color(0xFF6D6D6D)),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          dateLine,
                          style: const TextStyle(
                            fontSize: 19 * 0.72,
                            color: Color(0xFF4F4F4F),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () => _showTapFeedback('Review ride edit'),
                        borderRadius: BorderRadius.circular(8),
                        child: const Padding(
                          padding:
                              EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                          child: Row(
                            children: [
                              Icon(Icons.edit,
                                  size: 24, color: Color(0xFFC89200)),
                              SizedBox(width: 4),
                              Text(
                                'Edit',
                                style: TextStyle(
                                  fontSize: 20 * 0.72,
                                  color: Color(0xFFC89200),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    RichText(
                                      text: const TextSpan(
                                        children: [
                                          TextSpan(
                                            text: 'Dzire, Etios ',
                                            style: TextStyle(
                                              fontSize: 40 * 0.45,
                                              fontWeight: FontWeight.w800,
                                              color: Color(0xFF0F0F0F),
                                            ),
                                          ),
                                          TextSpan(
                                            text: 'or similar',
                                            style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w500,
                                              color: Color(0xFF555555),
                                              fontStyle: FontStyle.italic,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFC89200),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: const Text(
                                        '4.8 *',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 20 * 0.72,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    const Divider(
                                        color: Color(0xFFD5D5D5), thickness: 1),
                                    const SizedBox(height: 10),
                                    const Text(
                                      '4 Seats  |  AC',
                                      style: TextStyle(
                                        fontSize: 22 * 0.72,
                                        color: Color(0xFF3D3D3D),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              Container(
                                width: 106,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFCF8EA),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Column(
                                  children: [
                                    SizedBox(height: 16),
                                    Icon(Icons.directions_car_filled_outlined,
                                        size: 54, color: Color(0xFF8B6500)),
                                    SizedBox(height: 10),
                                    ColoredBox(
                                      color: Color(0xFFF8EFD8),
                                      child: SizedBox(
                                        width: double.infinity,
                                        child: Padding(
                                          padding:
                                              EdgeInsets.symmetric(vertical: 8),
                                          child: Text(
                                            'CNG',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              color: Color(0xFFC89200),
                                              fontSize: 20 * 0.72,
                                              fontWeight: FontWeight.w500,
                                            ),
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
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          decoration: const BoxDecoration(
                            color: Color(0xFFF8EFD8),
                            borderRadius: BorderRadius.vertical(
                                bottom: Radius.circular(16)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.health_and_safety_outlined,
                                  size: 22, color: Color(0xFF222222)),
                              const SizedBox(width: 8),
                              Expanded(
                                child: RichText(
                                  text: const TextSpan(
                                    style: TextStyle(
                                      fontSize: 20 * 0.72,
                                      color: Color(0xFF252525),
                                      fontWeight: FontWeight.w500,
                                    ),
                                    children: [
                                      TextSpan(text: 'Free cancellation till '),
                                      TextSpan(
                                        text: '1 hr',
                                        style: TextStyle(
                                            fontWeight: FontWeight.w800),
                                      ),
                                      TextSpan(text: ' of departure'),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Center(
                    child: Text(
                      '....',
                      style: TextStyle(
                        color: Color(0xFFC89200),
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        letterSpacing: 4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInclusionExclusionCard() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Inclusions & Exclusions',
            style: TextStyle(
              fontSize: 49 * 0.45,
              color: Color(0xFF111111),
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFDDDDDD)),
            ),
            child: Column(
              children: [
                _policyRow(
                  isIncluded: true,
                  spans: const [
                    TextSpan(text: 'Driver Allowance included'),
                  ],
                ),
                _policyRow(
                  isIncluded: true,
                  spans: const [
                    TextSpan(text: 'Waiting time upto '),
                    TextSpan(
                        text: '10 mins',
                        style: TextStyle(fontWeight: FontWeight.w800)),
                    TextSpan(text: ' included. Rs.1.75/min after that'),
                  ],
                ),
                _policyRow(
                  isIncluded: true,
                  spans: const [
                    TextSpan(
                        text: '2 Hrs',
                        style: TextStyle(fontWeight: FontWeight.w800)),
                    TextSpan(
                        text:
                            ' included. Rs3.0 per min will be charged beyond that'),
                  ],
                ),
                _policyRow(
                  isIncluded: true,
                  spans: const [
                    TextSpan(
                        text: '20 Kms',
                        style: TextStyle(fontWeight: FontWeight.w800)),
                    TextSpan(
                        text:
                            ' included. Rs22.7/km will be charged beyond that'),
                  ],
                ),
                _policyRow(
                  isIncluded: true,
                  spans: const [
                    TextSpan(text: 'Free cancellation till '),
                    TextSpan(
                        text: '1 hr before ride',
                        style: TextStyle(fontWeight: FontWeight.w800)),
                  ],
                ),
                _policyRow(
                  isIncluded: false,
                  spans: const [
                    TextSpan(
                        text: 'Toll Charges, ',
                        style: TextStyle(fontWeight: FontWeight.w800)),
                    TextSpan(text: 'Parking Charges & State Tax excluded'),
                  ],
                ),
                const SizedBox(height: 8),
                const Divider(color: Color(0xFFD9D9D9), thickness: 1),
                const SizedBox(height: 6),
                InkWell(
                  onTap: () => _showTapFeedback('Policies'),
                  borderRadius: BorderRadius.circular(10),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      children: [
                        Text(
                          'Policies',
                          style: TextStyle(
                            color: Color(0xFFC89200),
                            fontWeight: FontWeight.w700,
                            fontSize: 36 * 0.45,
                          ),
                        ),
                        Spacer(),
                        Icon(Icons.arrow_forward_ios,
                            size: 24, color: Color(0xFFC89200)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );

  Widget _policyRow({
    required bool isIncluded,
    required List<TextSpan> spans,
  }) =>
      InkWell(
        onTap: () => _showTapFeedback(
          isIncluded ? 'Inclusion detail' : 'Exclusion detail',
        ),
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                isIncluded ? Icons.check_circle : Icons.cancel,
                size: 22,
                color: isIncluded
                    ? const Color(0xFFC89200)
                    : const Color(0xFF8B6500),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      color: Color(0xFF222222),
                      fontSize: 20 * 0.72,
                      fontWeight: FontWeight.w500,
                      height: 1.35,
                    ),
                    children: spans,
                  ),
                ),
              ),
            ],
          ),
        ),
      );

  Widget _buildCouponAndOffersSection() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Coupon & Offers',
            style: TextStyle(
              fontSize: 49 * 0.45,
              color: Color(0xFF111111),
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFDDDDDD)),
            ),
            child: Column(
              children: [
                InkWell(
                  onTap: () => _showTapFeedback('Login benefits'),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8EFD8),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: Color(0xFFE5BE63),
                          child: Icon(Icons.key, color: Colors.black, size: 24),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Login Now for more Benefits',
                            style: TextStyle(
                              fontSize: 38 * 0.45,
                              color: Color(0xFF111111),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Icon(Icons.arrow_forward,
                            size: 36, color: Color(0xFF222222)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                InkWell(
                  onTap: () => _showTapFeedback('Apply coupon'),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFFFF),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFD6D6D6)),
                    ),
                    child: const Row(
                      children: [
                        Expanded(
                          child: Text(
                            'ENTER A COUPON',
                            style: TextStyle(
                              color: Color(0xFF949494),
                              fontSize: 22 * 0.72,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                        Text(
                          'Apply',
                          style: TextStyle(
                            color: Color(0xFFA3A3A3),
                            fontSize: 21 * 0.72,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );

  Widget _buildBottomPayBar() {
    const partPay = 280;
    const fullPay = 1018;
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: double.infinity,
            color: const Color(0xFFF8EFD8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: InkWell(
              onTap: _showPaymentInfo,
              borderRadius: BorderRadius.circular(8),
              child: const Text(
                'Pay Rs280 in advance to reserve and rest to driver.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF8B6500),
                  fontSize: 19 * 0.72,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          Container(
            width: double.infinity,
            color: const Color(0xFF3A3A3A),
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isCompact = constraints.maxWidth < 420;
                final payNowButton = Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: _openSelectedHolidayDetails,
                    borderRadius: BorderRadius.circular(14),
                    child: Ink(
                      height: 64,
                      width: isCompact ? double.infinity : 156,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        gradient: const LinearGradient(
                          colors: [Color(0xFFDBA92C), Color(0xFFC89200)],
                        ),
                      ),
                      child: const Center(
                        child: Text(
                          'PAY NOW',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 44 * 0.45,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                );

                final payOptions = Wrap(
                  spacing: 14,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _payOption(
                      title: 'Part Pay',
                      amount: 'Rs$partPay',
                      selected: _selectedPayMode == _PayMode.part,
                      onTap: () =>
                          setState(() => _selectedPayMode = _PayMode.part),
                    ),
                    _payOption(
                      title: 'Full Pay',
                      amount: 'Rs$fullPay',
                      selected: _selectedPayMode == _PayMode.full,
                      onTap: () =>
                          setState(() => _selectedPayMode = _PayMode.full),
                    ),
                    InkWell(
                      onTap: _showPaymentInfo,
                      borderRadius: BorderRadius.circular(16),
                      child: const Padding(
                        padding: EdgeInsets.all(2),
                        child: Icon(Icons.info_outline,
                            color: Colors.white, size: 30),
                      ),
                    ),
                  ],
                );

                if (isCompact) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      payOptions,
                      const SizedBox(height: 10),
                      payNowButton,
                    ],
                  );
                }

                return Row(
                  children: [
                    Expanded(child: payOptions),
                    const SizedBox(width: 10),
                    payNowButton,
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _payOption({
    required String title,
    required String amount,
    required bool selected,
    required VoidCallback onTap,
  }) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? const Color(0xFFC89200) : Colors.white,
                  width: 2.4,
                ),
              ),
              child: selected
                  ? Center(
                      child: Container(
                        width: 14,
                        height: 14,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFFC89200),
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20 * 0.72,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  amount,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22 * 0.72,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
}

class _BenefitItem extends StatelessWidget {
  const _BenefitItem({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Icon(icon, size: 42, color: const Color(0xFFC89200)),
          const SizedBox(height: 6),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 17 * 0.82,
              height: 1.25,
              color: Color(0xFF3C3C44),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      );
}

class _PackageOption {
  const _PackageOption({required this.hours, required this.kms});

  final int hours;
  final int kms;
}

class _HolidayItem {
  const _HolidayItem({
    required this.title,
    required this.subtitleBadge,
    required this.seatsAndAc,
    required this.basePrice,
    required this.imagePath,
  });

  final String title;
  final String subtitleBadge;
  final String seatsAndAc;
  final int basePrice;
  final String imagePath;
}

enum _PayMode { part, full }
