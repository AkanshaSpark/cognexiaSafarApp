import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:cognexiai_safar/features/holiday/screens/holiday_booking_confirmed_screen.dart';
import 'package:cognexiai_safar/features/holiday/screens/holiday_payment_details_screen.dart';
import 'package:cognexiai_safar/features/holiday/theme/holiday_app_theme.dart';
import 'package:cognexiai_safar/features/holiday/utils/holiday_responsive_utils.dart';
import 'package:cognexiai_safar/features/holiday/widgets/holiday_share_trip_dialog.dart';

class HolidayBookingDetailsScreen extends StatefulWidget {
  const HolidayBookingDetailsScreen({
    super.key,
    required this.pickupLocation,
    required this.dropLocation,
    required this.carTitle,
    required this.carImagePath,
    required this.tripDate,
    required this.tripTime,
    required this.totalFare,
    required this.seatsAndAc,
  });

  final String pickupLocation;
  final String dropLocation;
  final String carTitle;
  final String carImagePath;
  final DateTime tripDate;
  final TimeOfDay tripTime;
  final int totalFare;
  final String seatsAndAc;

  @override
  State<HolidayBookingDetailsScreen> createState() => _BookingDetailsScreenState();
}

enum _RideOptionCard { driverNote, ecoRideUpgrade, silentDrive }

class _BookingDetailsScreenState extends State<HolidayBookingDetailsScreen> {
  int _selectedRideOption = 0;
  String _driverNote = '';
  String _ecoRideNote = '';
  String _silentDriveNote = '';
  bool _isRideOptionDialogOpen = false;
  bool _isPaymentSuccessful = false;
  static const String _corporateBannerImagePath =
      'assets/holiday/images/offers/corporate_group_travel_banner.png.jpeg';

  @override
  Widget build(BuildContext context) {
    final responsive = HolidayResponsiveUtils.of(context);
    final edge = responsive.horizontalPadding;
    final radius = responsive.scaled(14);
    final fare = widget.totalFare;
    final baseFare = (fare * 0.84).round();
    const airportPickup = 500;
    const gst = 295;
    final discount = baseFare + airportPickup + gst - fare;

    return Scaffold(
      backgroundColor: HolidayAppTheme.pageBackground,
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFFFFF),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: const Color(0xFF111827),
        leading: IconButton(
          onPressed: () => Navigator.maybePop(context),
          icon: Icon(Icons.arrow_back, size: responsive.scaled(22)),
        ),
        centerTitle: true,
        title: Text(
          'Booking Details',
          style: TextStyle(
            fontSize: responsive.scaled(20),
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: responsive.scaled(12)),
            child: Row(
              children: [
                Icon(Icons.account_circle_outlined,
                    size: responsive.scaled(22)),
                SizedBox(width: responsive.scaled(4)),
                Text(
                  'Account',
                  style: TextStyle(
                    fontSize: responsive.scaled(13),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(edge, responsive.scaled(8), edge, edge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _summaryCard(responsive, radius),
            SizedBox(height: responsive.scaled(14)),
            _sectionTitle(responsive, 'Ride Options'),
            SizedBox(height: responsive.scaled(8)),
            _rideOptions(responsive),
            SizedBox(height: responsive.scaled(14)),
            _driverVehicleRow(responsive, radius),
            SizedBox(height: responsive.scaled(14)),
            _promoBanner(responsive, radius),
            SizedBox(height: responsive.scaled(14)),
            _sectionTitle(responsive, 'Fare Details & Payment'),
            SizedBox(height: responsive.scaled(8)),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(responsive.scaled(14)),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(radius),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Column(
                children: [
                  _fareRow(responsive, 'Base Fare', 'Rs $baseFare'),
                  _fareRow(
                      responsive, 'Airport Pickup Charge', 'Rs $airportPickup'),
                  _fareRow(responsive, 'GST', 'Rs $gst'),
                  _fareRow(
                    responsive,
                    'Discount Applied (20%)',
                    '-Rs $discount',
                    valueColor: const Color(0xFFC89200),
                    labelColor: const Color(0xFFC89200),
                  ),
                  Padding(
                    padding:
                        EdgeInsets.symmetric(vertical: responsive.scaled(8)),
                    child: const Divider(height: 1, color: Color(0xFFE5E7EB)),
                  ),
                  _fareRow(
                    responsive,
                    'Total Amount Payable',
                    'Rs $fare',
                    bold: true,
                  ),
                ],
              ),
            ),
            SizedBox(height: responsive.scaled(14)),
            _trustRow(responsive),
            SizedBox(height: responsive.scaled(14)),
            _bottomOffer(responsive, radius),
          ],
        ),
      ),
    );
  }

  Widget _summaryCard(HolidayResponsiveUtils responsive, double radius) =>
      LayoutBuilder(
        builder: (context, constraints) {
          final stacked = constraints.maxWidth < 760;

          final summary = _summaryBlock(
            responsive,
            title: 'Journey Summary',
            child: Text(
              '${widget.pickupLocation}\n${widget.dropLocation}',
              style: TextStyle(
                fontSize: responsive.scaled(14),
                fontWeight: FontWeight.w700,
                color: const Color(0xFF111827),
                height: 1.2,
              ),
            ),
          );

          final ride = _summaryBlock(
            responsive,
            title: 'Ride',
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(responsive.scaled(8)),
                  child: Image.asset(
                    widget.carImagePath,
                    width: responsive.scaled(56),
                    height: responsive.scaled(36),
                    fit: BoxFit.cover,
                  ),
                ),
                SizedBox(width: responsive.scaled(6)),
                Expanded(
                  child: Text(
                    widget.carTitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: responsive.scaled(13),
                      color: const Color(0xFF111827),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          );

          final dateTime = _summaryBlock(
            responsive,
            title: 'Date & Time',
            child: Text(
              '${DateFormat('dd MMM, EEE').format(widget.tripDate)}\n${widget.tripTime.format(context)}',
              style: TextStyle(
                fontSize: responsive.scaled(13.5),
                fontWeight: FontWeight.w700,
                color: const Color(0xFF111827),
                height: 1.3,
              ),
            ),
          );

          return Container(
            width: double.infinity,
            padding: EdgeInsets.all(responsive.scaled(12)),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: stacked
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      summary,
                      SizedBox(height: responsive.scaled(8)),
                      const Divider(height: 1, color: Color(0xFFE5E7EB)),
                      SizedBox(height: responsive.scaled(8)),
                      ride,
                      SizedBox(height: responsive.scaled(8)),
                      const Divider(height: 1, color: Color(0xFFE5E7EB)),
                      SizedBox(height: responsive.scaled(8)),
                      dateTime,
                    ],
                  )
                : Row(
                    children: [
                      Expanded(child: summary),
                      _vDivider(responsive),
                      Expanded(child: ride),
                      _vDivider(responsive),
                      Expanded(child: dateTime),
                    ],
                  ),
          );
        },
      );

  Widget _summaryBlock(
    HolidayResponsiveUtils responsive, {
    required String title,
    required Widget child,
  }) =>
      Padding(
        padding: EdgeInsets.symmetric(horizontal: responsive.scaled(6)),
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
            SizedBox(height: responsive.scaled(6)),
            child,
          ],
        ),
      );

  Widget _vDivider(HolidayResponsiveUtils responsive) => Container(
        width: 1,
        height: responsive.scaled(72),
        color: const Color(0xFFE5E7EB),
      );

  Widget _sectionTitle(HolidayResponsiveUtils responsive, String title) => Text(
        title,
        style: TextStyle(
          fontSize: responsive.scaled(24) * 0.8,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF0F172A),
        ),
      );

  Widget _rideOptions(HolidayResponsiveUtils responsive) {
    final items = [
      (
        icon: Icons.edit_note,
        title: 'Add Driver Note',
        subtitle: _notePreview(_driverNote, 'Special instructions'),
        option: _RideOptionCard.driverNote,
      ),
      (
        icon: Icons.eco_outlined,
        title: 'Eco-Ride Upgrade',
        subtitle: _notePreview(_ecoRideNote, 'Request hybrid or EV'),
        option: _RideOptionCard.ecoRideUpgrade,
      ),
      (
        icon: Icons.volume_off_outlined,
        title: 'Silent Drive',
        subtitle: _notePreview(_silentDriveNote, 'Peaceful journey'),
        option: _RideOptionCard.silentDrive,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final spacing = responsive.scaled(8);
        final isMobileRow = constraints.maxWidth < 760;
        final gridWidth = (constraints.maxWidth - (spacing * 2)) / 3;

        Widget buildCard(
          int index, {
          double? width,
          bool compact = false,
        }) {
          final item = items[index];
          final selected = _selectedRideOption == index;
          final hasSavedNote =
              _getRideOptionNote(item.option).trim().isNotEmpty;
          final cardRadius =
              compact ? responsive.scaled(10) : responsive.scaled(14);
          final iconSize =
              compact ? responsive.scaled(18) : responsive.scaled(24);
          final titleSize =
              compact ? responsive.scaled(11.2) : responsive.scaled(13.5);
          final subtitleSize =
              compact ? responsive.scaled(9.6) : responsive.scaled(11.5);
          final content = Container(
            padding: EdgeInsets.all(
              compact ? responsive.scaled(8) : responsive.scaled(12),
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(cardRadius),
              border: Border.all(
                color: selected
                    ? const Color(0xFFC89200)
                    : const Color(0xFFE5E7EB),
                width: selected ? 1.6 : 1,
              ),
            ),
            child: Column(
              children: [
                Icon(
                  item.icon,
                  color: selected
                      ? const Color(0xFFC89200)
                      : const Color(0xFF1F2937),
                  size: iconSize,
                ),
                SizedBox(
                    height:
                        compact ? responsive.scaled(5) : responsive.scaled(8)),
                Text(
                  item.title,
                  textAlign: TextAlign.center,
                  maxLines: compact ? 2 : 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: titleSize,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF111827),
                  ),
                ),
                SizedBox(height: responsive.scaled(2)),
                if (hasSavedNote)
                  Padding(
                    padding: EdgeInsets.only(bottom: responsive.scaled(4)),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: compact
                            ? responsive.scaled(6)
                            : responsive.scaled(8),
                        vertical: compact
                            ? responsive.scaled(2)
                            : responsive.scaled(3),
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFCF8EA),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Saved',
                        style: TextStyle(
                          fontSize: compact
                              ? responsive.scaled(9.2)
                              : responsive.scaled(10.5),
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF8B6500),
                        ),
                      ),
                    ),
                  ),
                Text(
                  item.subtitle,
                  textAlign: TextAlign.center,
                  maxLines: compact ? 1 : (hasSavedNote ? 2 : 1),
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: subtitleSize,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          );

          return InkWell(
            onTap: () async {
              if (_isRideOptionDialogOpen || !mounted) return;
              setState(() => _selectedRideOption = index);
              await _showRideOptionNoteDialog(item.option);
            },
            borderRadius: BorderRadius.circular(cardRadius),
            child: width == null
                ? content
                : SizedBox(width: width, child: content),
          );
        }

        if (isMobileRow) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(
                items.length,
                (index) => Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: index == items.length - 1 ? 0 : spacing,
                        ),
                        child: buildCard(index, compact: true),
                      ),
                    )),
          );
        }

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: List.generate(
            items.length,
            (index) => buildCard(index, width: gridWidth),
          ),
        );
      },
    );
  }

  Future<void> _showRideOptionNoteDialog(_RideOptionCard option) async {
    if (_isRideOptionDialogOpen || !mounted) return;

    _isRideOptionDialogOpen = true;
    final currentNote = _getRideOptionNote(option);
    final controller = TextEditingController(text: currentNote);
    String? savedNote;
    try {
      savedNote = await showDialog<String>(
        context: context,
        barrierDismissible: false,
        useRootNavigator: true,
        builder: (dialogContext) => AlertDialog(
          title: Text(_dialogTitleForRideOption(option)),
          content: SingleChildScrollView(
            child: TextField(
              controller: controller,
              maxLines: 4,
              maxLength: 140,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                hintText: _dialogHintForRideOption(option),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(
                dialogContext,
                rootNavigator: true,
              ).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(
                dialogContext,
                rootNavigator: true,
              ).pop(''),
              child: const Text('Clear'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(
                dialogContext,
                rootNavigator: true,
              ).pop(controller.text.trim()),
              child: const Text('Save'),
            ),
          ],
        ),
      );
    } finally {
      _isRideOptionDialogOpen = false;
      controller.dispose();
    }

    if (!mounted || savedNote == null) return;
    final note = savedNote;

    setState(() => _setRideOptionNote(option, note));
    Future<void>.delayed(const Duration(milliseconds: 30), () {
      if (!mounted) return;
      if (note.isEmpty) {
        _showInfo('${_rideOptionLabel(option)} note removed.');
        return;
      }
      _showInfo('${_rideOptionLabel(option)} note saved.');
    });
  }

  String _notePreview(String value, String fallback) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return fallback;
    return trimmed;
  }

  String _getRideOptionNote(_RideOptionCard option) {
    switch (option) {
      case _RideOptionCard.driverNote:
        return _driverNote;
      case _RideOptionCard.ecoRideUpgrade:
        return _ecoRideNote;
      case _RideOptionCard.silentDrive:
        return _silentDriveNote;
    }
  }

  void _setRideOptionNote(_RideOptionCard option, String value) {
    switch (option) {
      case _RideOptionCard.driverNote:
        _driverNote = value;
        break;
      case _RideOptionCard.ecoRideUpgrade:
        _ecoRideNote = value;
        break;
      case _RideOptionCard.silentDrive:
        _silentDriveNote = value;
        break;
    }
  }

  String _rideOptionLabel(_RideOptionCard option) {
    switch (option) {
      case _RideOptionCard.driverNote:
        return 'Driver';
      case _RideOptionCard.ecoRideUpgrade:
        return 'Eco-Ride';
      case _RideOptionCard.silentDrive:
        return 'Silent Drive';
    }
  }

  String _dialogTitleForRideOption(_RideOptionCard option) {
    switch (option) {
      case _RideOptionCard.driverNote:
        return 'Edit Driver Note';
      case _RideOptionCard.ecoRideUpgrade:
        return 'Edit Eco-Ride Note';
      case _RideOptionCard.silentDrive:
        return 'Edit Silent Drive Note';
    }
  }

  String _dialogHintForRideOption(_RideOptionCard option) {
    switch (option) {
      case _RideOptionCard.driverNote:
        return 'Ex: Please call on arrival, gate number 2.';
      case _RideOptionCard.ecoRideUpgrade:
        return 'Ex: Prefer EV or hybrid if available.';
      case _RideOptionCard.silentDrive:
        return 'Ex: Quiet cabin preferred for the trip.';
    }
  }

  Widget _driverVehicleRow(HolidayResponsiveUtils responsive, double radius) =>
      LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 560;
          final cardWidth = compact
              ? constraints.maxWidth
              : (constraints.maxWidth - responsive.scaled(8)) / 2;

          return Wrap(
            spacing: responsive.scaled(8),
            runSpacing: responsive.scaled(8),
            children: [
              SizedBox(
                  width: cardWidth, child: _driverCard(responsive, radius)),
              SizedBox(
                width: cardWidth,
                child: _vehicleCard(responsive, radius),
              ),
            ],
          );
        },
      );

  Widget _driverCard(HolidayResponsiveUtils responsive, double radius) => Container(
        padding: EdgeInsets.all(responsive.scaled(12)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle(responsive, 'Driver Details'),
            SizedBox(height: responsive.scaled(8)),
            Row(
              children: [
                CircleAvatar(
                  radius: responsive.scaled(24),
                  backgroundColor: const Color(0xFFE2E8F0),
                  child: Icon(
                    Icons.person,
                    size: responsive.scaled(28),
                    color: const Color(0xFF64748B),
                  ),
                ),
                SizedBox(width: responsive.scaled(10)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Assigned Driver',
                        style: TextStyle(
                          fontSize: responsive.scaled(16),
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF111827),
                        ),
                      ),
                      Text(
                        '4.8 â˜…â˜…â˜…â˜…â˜…',
                        style: TextStyle(
                          fontSize: responsive.scaled(12),
                          color: const Color(0xFFC89200),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: responsive.scaled(10)),
            OutlinedButton(
              onPressed: _requestDriverCall,
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFC89200),
                side: const BorderSide(color: Color(0xFFC89200)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(responsive.scaled(10)),
                ),
              ),
              child: const Text('Request Call'),
            ),
          ],
        ),
      );

  Widget _vehicleCard(HolidayResponsiveUtils responsive, double radius) =>
      Container(
        padding: EdgeInsets.all(responsive.scaled(12)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle(responsive, 'Vehicle Details'),
            SizedBox(height: responsive.scaled(8)),
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(responsive.scaled(10)),
                  child: Image.asset(
                    widget.carImagePath,
                    width: responsive.scaled(90),
                    height: responsive.scaled(56),
                    fit: BoxFit.cover,
                  ),
                ),
                SizedBox(width: responsive.scaled(8)),
                Expanded(
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: responsive.scaled(8),
                      vertical: responsive.scaled(6),
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEACB76),
                      borderRadius: BorderRadius.circular(responsive.scaled(8)),
                    ),
                    child: Text(
                      'DL 1C AB 1234',
                      style: TextStyle(
                        fontSize: responsive.scaled(14),
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1F2937),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: responsive.scaled(8)),
            Text(
              widget.seatsAndAc,
              style: TextStyle(
                fontSize: responsive.scaled(12),
                color: const Color(0xFF64748B),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );

  Widget _promoBanner(HolidayResponsiveUtils responsive, double radius) =>
      LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final compact = width < 370;
          final medium = width >= 370 && width < 620;
          final imageWidthFactor = compact ? 0.47 : (medium ? 0.56 : 0.62);
          final bannerHeight = compact
              ? responsive.scaled(94)
              : (medium ? responsive.scaled(104) : responsive.scaled(118));
          final titleSize = compact
              ? responsive.scaled(11.2)
              : (medium ? responsive.scaled(12) : responsive.scaled(13));
          final bodySize = compact
              ? responsive.scaled(9.8)
              : (medium ? responsive.scaled(10.6) : responsive.scaled(11.3));

          return Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(radius),
            child: InkWell(
              borderRadius: BorderRadius.circular(radius),
              onTap: _openCorporateTravelSheet,
              child: Ink(
                height: bannerHeight,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(radius),
                  gradient: const LinearGradient(
                    colors: [
                      HolidayAppTheme.primaryGoldDark,
                      HolidayAppTheme.primaryGold
                    ],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: FractionallySizedBox(
                        widthFactor: imageWidthFactor,
                        heightFactor: 1,
                        child: Image.asset(
                          _corporateBannerImagePath,
                          fit: BoxFit.cover,
                          alignment: Alignment.centerRight,
                          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                        ),
                      ),
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Color(0xEA6F5100),
                            Color(0xC79F7300),
                            Color(0x665A4100),
                            Color(0x00C89200),
                          ],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          stops: [0.0, 0.42, 0.74, 1.0],
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.all(responsive.scaled(12)),
                      child: FractionallySizedBox(
                        widthFactor: compact ? 0.74 : 0.65,
                        alignment: Alignment.centerLeft,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Corporate & Group Travel',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: HolidayAppTheme.primaryGoldSoft,
                                fontSize: titleSize,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(height: responsive.scaled(2)),
                            Text(
                              'Tailored for your team.',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.96),
                                fontSize: bodySize,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              'Group bookings & corporate profiles.',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.96),
                                fontSize: bodySize,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: responsive.scaled(2)),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Book with Ease',
                                  style: TextStyle(
                                    color: HolidayAppTheme.primaryGoldSoft,
                                    fontSize: bodySize,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                SizedBox(width: responsive.scaled(6)),
                                Icon(
                                  Icons.arrow_forward_rounded,
                                  size: responsive.scaled(14),
                                  color: HolidayAppTheme.primaryGoldSoft,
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
            ),
          );
        },
      );

  Widget _fareRow(
    HolidayResponsiveUtils responsive,
    String label,
    String value, {
    bool bold = false,
    Color? labelColor,
    Color? valueColor,
  }) =>
      Padding(
        padding: EdgeInsets.symmetric(vertical: responsive.scaled(2.5)),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: responsive.scaled(bold ? 16 : 14),
                  color: labelColor ?? const Color(0xFF1F2937),
                  fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
                ),
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: responsive.scaled(bold ? 16 : 14),
                color: valueColor ?? const Color(0xFF111827),
                fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
              ),
            ),
          ],
        ),
      );

  Widget _trustRow(HolidayResponsiveUtils responsive) => Wrap(
        spacing: responsive.scaled(10),
        runSpacing: responsive.scaled(8),
        children: const [
          _TrustItem(icon: Icons.sell_outlined, title: 'Best Prices'),
          _TrustItem(
              icon: Icons.verified_user_outlined, title: 'Verified Drivers'),
          _TrustItem(icon: Icons.headset_mic_outlined, title: '24x7 Support'),
          _TrustItem(icon: Icons.cancel_outlined, title: 'Easy Cancellations'),
        ],
      );

  Widget _bottomOffer(HolidayResponsiveUtils responsive, double radius) =>
      LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 620;
          final actionButtons = _bookingActionButtons(responsive);

          return Container(
            width: double.infinity,
            padding: EdgeInsets.all(responsive.scaled(12)),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(color: const Color(0xFFF8EFD8)),
            ),
            child: compact
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.account_balance_wallet_outlined,
                            color: const Color(0xFFC89200),
                            size: responsive.scaled(24),
                          ),
                          SizedBox(width: responsive.scaled(8)),
                          Expanded(
                            child: Text(
                              'Save More on Holidays! Apply best offers.',
                              style: TextStyle(
                                fontSize: responsive.scaled(12.5),
                                color: const Color(0xFF334155),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: responsive.scaled(10)),
                      actionButtons,
                    ],
                  )
                : Row(
                    children: [
                      Icon(
                        Icons.account_balance_wallet_outlined,
                        color: const Color(0xFFC89200),
                        size: responsive.scaled(24),
                      ),
                      SizedBox(width: responsive.scaled(8)),
                      Expanded(
                        child: Text(
                          'Save More on Holidays! Apply best offers.',
                          style: TextStyle(
                            fontSize: responsive.scaled(12.5),
                            color: const Color(0xFF334155),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      SizedBox(width: responsive.scaled(8)),
                      SizedBox(
                        width: responsive.scaled(330),
                        child: actionButtons,
                      ),
                    ],
                  ),
          );
        },
      );

  Widget _bookingActionButtons(HolidayResponsiveUtils responsive) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            child: _bookingActionButton(
              responsive: responsive,
              label: 'Pay Now',
              onPressed: _isPaymentSuccessful ? null : _openPaymentDetails,
            ),
          ),
          SizedBox(height: responsive.scaled(8)),
          Row(
            children: [
              Expanded(
                child: _bookingActionButton(
                  responsive: responsive,
                  label: 'Booking Summary',
                  onPressed: _isPaymentSuccessful ? null : _openBookingSummary,
                ),
              ),
              SizedBox(width: responsive.scaled(8)),
              Expanded(
                child: _bookingActionButton(
                  responsive: responsive,
                  label: 'Share Ticket',
                  onPressed: _isPaymentSuccessful ? _shareTicket : null,
                ),
              ),
            ],
          ),
        ],
      );

  Widget _bookingActionButton({
    required HolidayResponsiveUtils responsive,
    required String label,
    required VoidCallback? onPressed,
  }) =>
      ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFC89200),
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFFE5E7EB),
          disabledForegroundColor: const Color(0xFF94A3B8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(responsive.scaled(10)),
          ),
          elevation: 0,
          padding: EdgeInsets.symmetric(vertical: responsive.scaled(11)),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: responsive.scaled(12),
            fontWeight: FontWeight.w700,
          ),
        ),
      );

  void _openBookingSummary() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HolidayBookingConfirmedScreen(
          pickupLocation: widget.pickupLocation,
          dropLocation: widget.dropLocation,
          rideTitle: widget.carTitle,
          carImagePath: widget.carImagePath,
          tripDate: widget.tripDate,
          tripTime: widget.tripTime,
          totalFare: widget.totalFare,
          openBookingSummaryOnStart: true,
          initialPaymentDone: _isPaymentSuccessful,
        ),
      ),
    );
  }

  Future<void> _openPaymentDetails() async {
    final paymentSuccess = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => HolidayPaymentDetailsScreen(
          pickupLocation: widget.pickupLocation,
          dropLocation: widget.dropLocation,
          rideTitle: widget.carTitle,
          tripDate: widget.tripDate,
          tripTime: widget.tripTime,
          totalFare: widget.totalFare,
        ),
      ),
    );

    if (!mounted || paymentSuccess != true) return;
    setState(() => _isPaymentSuccessful = true);
  }

  Future<void> _showPaymentSuccessDialog() async {
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Payment Successful'),
        content: const Text('Payment done successfully.'),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFC89200),
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _shareTicket() async {
    await showHolidayShareTripDialog(
      context: context,
      shareText: _ticketShareText(),
      trackingLink: _trackingLink(),
      recipientName: widget.carTitle,
      recipientRole: 'Holiday Trip',
    );
  }

  String _ticketShareText() => 'Holiday Ticket\n'
      'Pickup: ${widget.pickupLocation}\n'
      'Drop: ${widget.dropLocation}\n'
      'Ride: ${widget.carTitle}\n'
      'Date: ${DateFormat('dd MMM, EEE').format(widget.tripDate)}\n'
      'Time: ${widget.tripTime.format(context)}\n'
      'Amount: Rs ${widget.totalFare}\n'
      'Track: ${_trackingLink()}';

  String _trackingLink() {
    final tripKey = DateFormat('yyyyMMddHHmm').format(
      DateTime(
        widget.tripDate.year,
        widget.tripDate.month,
        widget.tripDate.day,
        widget.tripTime.hour,
        widget.tripTime.minute,
      ),
    );
    return 'https://cognexiai-safar.app/Holiday/track/$tripKey';
  }

  Future<void> _openCorporateTravelSheet() async {
    final responsive = HolidayResponsiveUtils.of(context);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => SafeArea(
        top: false,
        child: DraggableScrollableSheet(
          initialChildSize: 0.72,
          minChildSize: 0.5,
          maxChildSize: 0.94,
          expand: false,
          builder: (context, controller) {
            return Container(
              decoration: const BoxDecoration(
                color: Color(0xFFFAFAFA),
                borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
              ),
              child: ListView(
                controller: controller,
                padding: EdgeInsets.fromLTRB(
                  responsive.horizontalPadding,
                  responsive.scaled(10),
                  responsive.horizontalPadding,
                  responsive.scaled(18),
                ),
                children: [
                  Center(
                    child: Container(
                      width: responsive.scaled(36),
                      height: responsive.scaled(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD1D5DB),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  SizedBox(height: responsive.scaled(12)),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Corporate Travel Program',
                              style: TextStyle(
                                color: const Color(0xFF111827),
                                fontSize: responsive.scaled(18),
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: responsive.scaled(2)),
                            Text(
                              'Built for teams that book daily rides at scale.',
                              style: TextStyle(
                                color: const Color(0xFF475569),
                                fontSize: responsive.scaled(12.5),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(sheetContext),
                        icon: const Icon(Icons.close_rounded),
                        color: const Color(0xFF334155),
                      ),
                    ],
                  ),
                  SizedBox(height: responsive.scaled(10)),
                  _corporateHeroCard(responsive),
                  SizedBox(height: responsive.scaled(12)),
                  Text(
                    'What You Get',
                    style: TextStyle(
                      color: const Color(0xFF111827),
                      fontSize: responsive.scaled(16),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: responsive.scaled(8)),
                  _corporateFeatures(responsive),
                  SizedBox(height: responsive.scaled(12)),
                  Text(
                    'Popular Use Cases',
                    style: TextStyle(
                      color: const Color(0xFF111827),
                      fontSize: responsive.scaled(16),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: responsive.scaled(8)),
                  _useCaseTile(
                    responsive,
                    title: 'Airport and Intercity Transfers',
                    subtitle:
                        'Pre-scheduled rides for employees, clients, and events.',
                  ),
                  SizedBox(height: responsive.scaled(8)),
                  _useCaseTile(
                    responsive,
                    title: 'Daily Office Commute',
                    subtitle:
                        'Centralized billing with optional policy controls.',
                  ),
                  SizedBox(height: responsive.scaled(14)),
                  _corporateActionBar(responsive, sheetContext),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _corporateHeroCard(HolidayResponsiveUtils responsive) => Container(
        width: double.infinity,
        padding: EdgeInsets.all(responsive.scaled(12)),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(responsive.scaled(14)),
          gradient: const LinearGradient(
            colors: [HolidayAppTheme.primaryGoldDark, HolidayAppTheme.primaryGold],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Smart Booking Controls',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: responsive.scaled(14.5),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: responsive.scaled(3)),
                  Text(
                    'Dedicated support, GST invoices, and expense-friendly reporting.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.95),
                      fontSize: responsive.scaled(11.5),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: responsive.scaled(10)),
            ClipRRect(
              borderRadius: BorderRadius.circular(responsive.scaled(10)),
              child: Image.asset(
                _corporateBannerImagePath,
                width: responsive.scaled(84),
                height: responsive.scaled(58),
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: responsive.scaled(84),
                  height: responsive.scaled(58),
                  color: const Color(0xFFE2E8F0),
                ),
              ),
            ),
          ],
        ),
      );

  Widget _corporateFeatures(HolidayResponsiveUtils responsive) => LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 560;
          final tileWidth = compact
              ? constraints.maxWidth
              : (constraints.maxWidth - responsive.scaled(8)) / 2;

          return Wrap(
            spacing: responsive.scaled(8),
            runSpacing: responsive.scaled(8),
            children: [
              _featureTile(
                responsive: responsive,
                width: tileWidth,
                icon: Icons.receipt_long_outlined,
                title: 'Unified Billing',
                subtitle: 'Monthly invoice and GST-ready statements.',
              ),
              _featureTile(
                responsive: responsive,
                width: tileWidth,
                icon: Icons.policy_outlined,
                title: 'Travel Policies',
                subtitle: 'Set category-wise booking and spend limits.',
              ),
              _featureTile(
                responsive: responsive,
                width: tileWidth,
                icon: Icons.support_agent_outlined,
                title: 'Priority Support',
                subtitle: 'Fast help for urgent ride changes.',
              ),
              _featureTile(
                responsive: responsive,
                width: tileWidth,
                icon: Icons.analytics_outlined,
                title: 'Usage Insights',
                subtitle: 'Track trends by team, route, and cost center.',
              ),
            ],
          );
        },
      );

  Widget _featureTile({
    required HolidayResponsiveUtils responsive,
    required double width,
    required IconData icon,
    required String title,
    required String subtitle,
  }) =>
      Container(
        width: width,
        padding: EdgeInsets.all(responsive.scaled(10)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(responsive.scaled(12)),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0F000000),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: responsive.scaled(30),
              height: responsive.scaled(30),
              decoration: BoxDecoration(
                color: HolidayAppTheme.primaryGoldSoft,
                borderRadius: BorderRadius.circular(responsive.scaled(9)),
              ),
              child: Icon(
                icon,
                color: HolidayAppTheme.primaryGoldDark,
                size: responsive.scaled(18),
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
                      color: const Color(0xFF111827),
                      fontSize: responsive.scaled(12.8),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: responsive.scaled(2)),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: const Color(0xFF475569),
                      fontSize: responsive.scaled(11.2),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _useCaseTile(
    HolidayResponsiveUtils responsive, {
    required String title,
    required String subtitle,
  }) =>
      Container(
        width: double.infinity,
        padding: EdgeInsets.all(responsive.scaled(10)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(responsive.scaled(12)),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.check_circle_rounded,
              size: responsive.scaled(18),
              color: HolidayAppTheme.primaryGold,
            ),
            SizedBox(width: responsive.scaled(8)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: const Color(0xFF0F172A),
                      fontSize: responsive.scaled(12.8),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: responsive.scaled(2)),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: const Color(0xFF475569),
                      fontSize: responsive.scaled(11.2),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _corporateActionBar(
    HolidayResponsiveUtils responsive,
    BuildContext sheetContext,
  ) =>
      LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 520;

          final secondaryButton = OutlinedButton.icon(
            onPressed: () {
              Navigator.pop(sheetContext);
              _showInfo(
                  'Corporate callback requested. Our team will reach out shortly.');
            },
            icon: const Icon(Icons.phone_in_talk_outlined),
            label: const Text('Request Callback'),
            style: OutlinedButton.styleFrom(
              foregroundColor: HolidayAppTheme.primaryGoldDark,
              side: const BorderSide(color: HolidayAppTheme.primaryGold),
              padding: EdgeInsets.symmetric(vertical: responsive.scaled(10)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(responsive.scaled(10)),
              ),
            ),
          );

          final primaryButton = ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(sheetContext);
              _showInfo('Corporate booking options loaded for this trip.');
            },
            icon: const Icon(Icons.business_center_outlined),
            label: const Text('Use Corporate Plan'),
            style: ElevatedButton.styleFrom(
              backgroundColor: HolidayAppTheme.primaryGold,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(vertical: responsive.scaled(10)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(responsive.scaled(10)),
              ),
              elevation: 0,
            ),
          );

          if (compact) {
            return Column(
              children: [
                SizedBox(width: double.infinity, child: secondaryButton),
                SizedBox(height: responsive.scaled(8)),
                SizedBox(width: double.infinity, child: primaryButton),
              ],
            );
          }

          return Row(
            children: [
              Expanded(child: secondaryButton),
              SizedBox(width: responsive.scaled(8)),
              Expanded(child: primaryButton),
            ],
          );
        },
      );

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

  void _requestDriverCall() {
    _showInfo('Driver callback requested at +91 9811198111.');
  }
}

class _TrustItem extends StatelessWidget {
  const _TrustItem({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    final responsive = HolidayResponsiveUtils.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: const Color(0xFFC89200), size: responsive.scaled(17)),
        SizedBox(width: responsive.scaled(4)),
        Text(
          title,
          style: TextStyle(
            fontSize: responsive.scaled(12),
            color: const Color(0xFF334155),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
