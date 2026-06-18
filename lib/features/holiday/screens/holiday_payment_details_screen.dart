import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:cognexiai_safar/features/holiday/theme/holiday_app_theme.dart';
import 'package:cognexiai_safar/features/holiday/utils/holiday_responsive_utils.dart';
import 'package:cognexiai_safar/features/holiday/widgets/holiday_share_trip_dialog.dart';
import 'package:cognexiai_safar/shared/widgets/common_payment_method_screen.dart';

class HolidayPaymentDetailsScreen extends StatefulWidget {
  const HolidayPaymentDetailsScreen({
    super.key,
    required this.pickupLocation,
    required this.dropLocation,
    required this.rideTitle,
    required this.tripDate,
    required this.tripTime,
    required this.totalFare,
  });

  final String pickupLocation;
  final String dropLocation;
  final String rideTitle;
  final DateTime tripDate;
  final TimeOfDay tripTime;
  final int totalFare;

  @override
  State<HolidayPaymentDetailsScreen> createState() =>
      _PaymentDetailsScreenState();
}

enum _PaymentMode {
  razorpay,
  upi,
  qr,
  savedCards,
  card,
  netBanking,
  wallet,
  emi,
  payLater,
  cash,
}

class _PaymentDetailsScreenState extends State<HolidayPaymentDetailsScreen> {
  _PaymentMode _selectedMode = _PaymentMode.razorpay;
  String _selectedBank = 'HDFC Bank';
  int _secondsRemaining = 10 * 60;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining == 0) {
        timer.cancel();
        return;
      }
      if (!mounted) return;
      setState(() => _secondsRemaining--);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final responsive = HolidayResponsiveUtils.of(context);
    final radius = responsive.scaled(14);
    final edge = responsive.horizontalPadding;
    final tripDateText = DateFormat('dd MMM').format(widget.tripDate);
    final tripTimeText = widget.tripTime.format(context);

    return Scaffold(
      backgroundColor: HolidayAppTheme.pageBackground,
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAFAFA),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: const Color(0xFF111827),
        centerTitle: true,
        title: Text(
          'Payment Details',
          style: TextStyle(
            fontSize: responsive.scaled(20),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      bottomNavigationBar: _bottomPayBar(responsive),
      body: SafeArea(
        top: false,
        child: Container(
          color: HolidayAppTheme.pageBackground,
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              edge,
              responsive.scaled(8),
              edge,
              responsive.scaled(120),
            ),
            children: [
              _paymentLockCard(responsive, radius),
              SizedBox(height: responsive.scaled(12)),
              _journeyFareLockCard(
                responsive: responsive,
                radius: radius,
                tripDateText: tripDateText,
                tripTimeText: tripTimeText,
              ),
              SizedBox(height: responsive.scaled(12)),
              Text(
                'Select Payment Method',
                style: TextStyle(
                  fontSize: responsive.scaled(32) * 0.7,
                  color: const Color(0xFF111827),
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: responsive.scaled(8)),
              _paymentMethodsCard(responsive, radius),
              SizedBox(height: responsive.scaled(12)),
              _securityTrustCard(responsive, radius),
            ],
          ),
        ),
      ),
    );
  }

  Widget _paymentLockCard(HolidayResponsiveUtils responsive, double radius) =>
      Container(
        width: double.infinity,
        padding: EdgeInsets.all(responsive.scaled(12)),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF7A5900), Color(0xFFC89200)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(radius),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1A000000),
              offset: Offset(0, 2),
              blurRadius: 6,
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: responsive.scaled(46),
              height: responsive.scaled(46),
              decoration: const BoxDecoration(
                color: Color(0xFFC89200),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.lock_clock_outlined,
                size: responsive.scaled(26),
                color: Colors.white,
              ),
            ),
            SizedBox(width: responsive.scaled(10)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Payment Lock (Secure) - Confirming in ${_timeText()}',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.95),
                      fontSize: responsive.scaled(13),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: responsive.scaled(2)),
                  Text(
                    _timeText(),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: responsive.scaled(46) * 0.62,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _journeyFareLockCard({
    required HolidayResponsiveUtils responsive,
    required double radius,
    required String tripDateText,
    required String tripTimeText,
  }) =>
      Container(
        width: double.infinity,
        padding: EdgeInsets.all(responsive.scaled(12)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x12000000),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Journey & Fare Lock',
                    style: TextStyle(
                      color: const Color(0xFF111827),
                      fontSize: responsive.scaled(16),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: responsive.scaled(4)),
                  Text(
                    '${widget.pickupLocation} to ${widget.dropLocation} | ${widget.rideTitle} | $tripDateText, $tripTimeText',
                    style: TextStyle(
                      color: const Color(0xFF334155),
                      fontSize: responsive.scaled(13),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: responsive.scaled(2)),
                  Text(
                    '$tripDateText, $tripTimeText',
                    style: TextStyle(
                      color: const Color(0xFF111827),
                      fontSize: responsive.scaled(20) * 0.75,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: responsive.scaled(8)),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'Fare Locked at',
                  style: TextStyle(
                    color: const Color(0xFF475569),
                    fontSize: responsive.scaled(12),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  _amount(widget.totalFare),
                  style: TextStyle(
                    color: const Color(0xFF111827),
                    fontSize: responsive.scaled(42) * 0.63,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  'Price guaranteed for 10 minutes',
                  style: TextStyle(
                    color: const Color(0xFF334155),
                    fontSize: responsive.scaled(11.5),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      );

  Widget _paymentMethodsCard(
          HolidayResponsiveUtils responsive, double radius) =>
      Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x12000000),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            _modeTile(
              responsive: responsive,
              mode: _PaymentMode.razorpay,
              title: 'Razorpay Checkout',
              subtitle: 'UPI, cards, wallets, EMI and pay later',
              trailing: _tagPill(responsive, 'Recommended'),
            ),
            _divider(),
            _modeTile(
              responsive: responsive,
              mode: _PaymentMode.upi,
              title: 'UPI',
              subtitle: 'UPI ID, apps, scanner and QR',
              trailing: Wrap(
                spacing: responsive.scaled(6),
                children: [
                  _tagPill(responsive, 'GPay'),
                  _tagPill(responsive, 'PhonePe'),
                  _tagPill(responsive, 'Paytm'),
                ],
              ),
            ),
            _divider(),
            _modeTile(
              responsive: responsive,
              mode: _PaymentMode.qr,
              title: 'Scan / QR Code',
              subtitle: 'Show QR, open UPI app, copy or share QR link',
              trailing: Icon(
                Icons.qr_code_2_rounded,
                color: const Color(0xFFC89200),
                size: responsive.scaled(22),
              ),
            ),
            _divider(),
            _modeTile(
              responsive: responsive,
              mode: _PaymentMode.savedCards,
              title: 'Saved Cards',
              subtitle: 'One-Tap Secure Payment',
              expandedChild: _savedCardsContent(responsive),
            ),
            _divider(),
            _modeTile(
              responsive: responsive,
              mode: _PaymentMode.card,
              title: 'Credit/Debit Card',
              trailing: ElevatedButton.icon(
                onPressed: _showAddCardDialog,
                icon: const Icon(Icons.add_circle_outline, size: 16),
                label: const Text('Add New Card'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFC89200),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: EdgeInsets.symmetric(
                    horizontal: responsive.scaled(10),
                    vertical: responsive.scaled(8),
                  ),
                ),
              ),
            ),
            _divider(),
            _modeTile(
              responsive: responsive,
              mode: _PaymentMode.netBanking,
              title: 'Net Banking',
              trailing: _bankSelector(responsive),
            ),
            _divider(),
            _modeTile(
              responsive: responsive,
              mode: _PaymentMode.wallet,
              title: 'Wallets',
              subtitle: 'Paytm, Mobikwik, Amazon Pay and Freecharge',
            ),
            _divider(),
            _modeTile(
              responsive: responsive,
              mode: _PaymentMode.emi,
              title: 'EMI Options',
              subtitle: 'Choose monthly instalment plans',
            ),
            _divider(),
            _modeTile(
              responsive: responsive,
              mode: _PaymentMode.payLater,
              title: 'Pay Later',
              subtitle: 'Simpl, LazyPay and postpaid partners',
            ),
            _divider(),
            _modeTile(
              responsive: responsive,
              mode: _PaymentMode.cash,
              title: 'Cash',
              subtitle: 'Pay at destination. Exact change appreciated',
            ),
          ],
        ),
      );

  Future<void> _showAddCardDialog() async {
    final cardNumberController = TextEditingController();
    final holderNameController = TextEditingController();
    final expiryController = TextEditingController();

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add New Card'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: cardNumberController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Card Number',
                  hintText: '1234 5678 9012 3456',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: holderNameController,
                decoration: const InputDecoration(
                  labelText: 'Card Holder Name',
                  hintText: 'Name on card',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: expiryController,
                keyboardType: TextInputType.datetime,
                decoration: const InputDecoration(
                  labelText: 'Expiry',
                  hintText: 'MM/YY',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (cardNumberController.text.trim().isEmpty ||
                  holderNameController.text.trim().isEmpty ||
                  expiryController.text.trim().isEmpty) {
                return;
              }
              Navigator.pop(dialogContext, true);
            },
            child: const Text('Save Card'),
          ),
        ],
      ),
    );

    cardNumberController.dispose();
    holderNameController.dispose();
    expiryController.dispose();

    if (!mounted || saved != true) return;
    setState(() => _selectedMode = _PaymentMode.card);
    _showInfo('Card saved successfully. You can use it for this payment.');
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

  Widget _savedCardsContent(HolidayResponsiveUtils responsive) => Padding(
        padding: EdgeInsets.only(
          top: responsive.scaled(8),
          left: responsive.scaled(2),
          right: responsive.scaled(2),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 560;
            final cardWidth = compact
                ? constraints.maxWidth
                : (constraints.maxWidth - responsive.scaled(10) * 2) / 3;

            return Wrap(
              spacing: responsive.scaled(10),
              runSpacing: responsive.scaled(10),
              children: [
                _savedCardWidget(
                  responsive: responsive,
                  width: cardWidth,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF8B6500), Color(0xFF7A5900)],
                  ),
                  title: 'VISA',
                  number: '**** 4321',
                  expiry: 'Exp. 00/1221',
                ),
                _savedCardWidget(
                  responsive: responsive,
                  width: cardWidth,
                  gradient: const LinearGradient(
                    colors: [Color(0xFFE5E7EB), Color(0xFFFFFFFF)],
                  ),
                  title: 'Mastercard',
                  number: '**** 1234',
                  expiry: 'Exp. 00/1234',
                  darkText: true,
                ),
                Container(
                  width: cardWidth,
                  padding: EdgeInsets.all(responsive.scaled(10)),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFCF8EA),
                    borderRadius: BorderRadius.circular(responsive.scaled(10)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Primary Saver',
                        style: TextStyle(
                          color: const Color(0xFF111827),
                          fontSize: responsive.scaled(13),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: responsive.scaled(6)),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                          horizontal: responsive.scaled(8),
                          vertical: responsive.scaled(8),
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFC89200),
                          borderRadius:
                              BorderRadius.circular(responsive.scaled(8)),
                        ),
                        child: Text(
                          'Saved Visa Cards',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: responsive.scaled(12),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      );

  Widget _savedCardWidget({
    required HolidayResponsiveUtils responsive,
    required double width,
    required LinearGradient gradient,
    required String title,
    required String number,
    required String expiry,
    bool darkText = false,
  }) {
    final color = darkText ? const Color(0xFF111827) : Colors.white;
    return Container(
      width: width,
      padding: EdgeInsets.all(responsive.scaled(10)),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(responsive.scaled(10)),
        gradient: gradient,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: color,
              fontSize: responsive.scaled(13),
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: responsive.scaled(10)),
          Text(
            number,
            style: TextStyle(
              color: color,
              fontSize: responsive.scaled(14),
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
          SizedBox(height: responsive.scaled(4)),
          Text(
            expiry,
            style: TextStyle(
              color: color.withValues(alpha: 0.92),
              fontSize: responsive.scaled(11),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _modeTile({
    required HolidayResponsiveUtils responsive,
    required _PaymentMode mode,
    required String title,
    String? subtitle,
    Widget? trailing,
    Widget? expandedChild,
  }) {
    final selected = _selectedMode == mode;

    return InkWell(
      onTap: () => setState(() => _selectedMode = mode),
      child: Container(
        width: double.infinity,
        color: selected ? const Color(0xFFFCF8EA) : const Color(0xFFFAFAFA),
        padding: EdgeInsets.all(responsive.scaled(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: selected
                      ? const Color(0xFFC89200)
                      : const Color(0xFF94A3B8),
                  size: responsive.scaled(21),
                ),
                SizedBox(width: responsive.scaled(10)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: const Color(0xFF111827),
                          fontSize: responsive.scaled(16),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (subtitle != null) ...[
                        SizedBox(height: responsive.scaled(2)),
                        Text(
                          subtitle,
                          style: TextStyle(
                            color: const Color(0xFF334155),
                            fontSize: responsive.scaled(12),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (trailing != null) trailing,
              ],
            ),
            if (selected && expandedChild != null) expandedChild,
          ],
        ),
      ),
    );
  }

  Widget _bankSelector(HolidayResponsiveUtils responsive) => Container(
        padding: EdgeInsets.symmetric(
          horizontal: responsive.scaled(10),
          vertical: responsive.scaled(8),
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(responsive.scaled(8)),
          border: Border.all(color: const Color(0xFFD1D5DB)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _selectedBank,
              style: TextStyle(
                fontSize: responsive.scaled(12.5),
                color: const Color(0xFF111827),
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(width: responsive.scaled(6)),
            PopupMenuButton<String>(
              icon: const Icon(Icons.keyboard_arrow_down_rounded),
              padding: EdgeInsets.zero,
              tooltip: 'Choose bank',
              onSelected: (value) => setState(() => _selectedBank = value),
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'HDFC Bank', child: Text('HDFC Bank')),
                PopupMenuItem(value: 'ICICI Bank', child: Text('ICICI Bank')),
                PopupMenuItem(value: 'SBI', child: Text('SBI')),
                PopupMenuItem(value: 'Axis Bank', child: Text('Axis Bank')),
              ],
            ),
          ],
        ),
      );

  Widget _securityTrustCard(HolidayResponsiveUtils responsive, double radius) =>
      Container(
        width: double.infinity,
        padding: EdgeInsets.all(responsive.scaled(12)),
        decoration: BoxDecoration(
          color: const Color(0xFFFCF8EA),
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: const Color(0xFFF8EFD8)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x10000000),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Security & Trust',
              style: TextStyle(
                color: const Color(0xFF111827),
                fontSize: responsive.scaled(16),
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: responsive.scaled(10)),
            LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxWidth < 560;
                final itemWidth = compact
                    ? (constraints.maxWidth - responsive.scaled(8)) / 2
                    : (constraints.maxWidth - responsive.scaled(16)) / 3;
                return Wrap(
                  spacing: responsive.scaled(8),
                  runSpacing: responsive.scaled(8),
                  children: [
                    _trustItem(
                      responsive: responsive,
                      width: itemWidth,
                      icon: Icons.verified_user_outlined,
                      title: 'PCI-DSS',
                      subtitle: 'Certified',
                    ),
                    _trustItem(
                      responsive: responsive,
                      width: itemWidth,
                      icon: Icons.lock_outline,
                      title: 'SSL',
                      subtitle: 'Secure Connection',
                    ),
                    _trustItem(
                      responsive: responsive,
                      width: itemWidth,
                      icon: Icons.credit_card_outlined,
                      title: 'Verified',
                      subtitle: 'By Visa/Mastercard',
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      );

  Widget _trustItem({
    required HolidayResponsiveUtils responsive,
    required double width,
    required IconData icon,
    required String title,
    required String subtitle,
  }) =>
      Container(
        width: width,
        padding: EdgeInsets.all(responsive.scaled(8)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(responsive.scaled(10)),
          border: Border.all(color: const Color(0xFFF8EFD8)),
        ),
        child: Row(
          children: [
            Icon(icon,
                size: responsive.scaled(18), color: const Color(0xFFC89200)),
            SizedBox(width: responsive.scaled(6)),
            Expanded(
              child: Text(
                '$title\n$subtitle',
                style: TextStyle(
                  fontSize: responsive.scaled(11.5),
                  color: const Color(0xFF1F2937),
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
              ),
            ),
          ],
        ),
      );

  Widget _bottomPayBar(HolidayResponsiveUtils responsive) => SafeArea(
        top: false,
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(
              top: BorderSide(color: Color(0xFFE5E7EB)),
            ),
          ),
          padding: EdgeInsets.fromLTRB(
            responsive.horizontalPadding,
            responsive.scaled(8),
            responsive.horizontalPadding,
            responsive.scaled(8),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 460;
              final payButton = ElevatedButton(
                onPressed: _continuePayment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFC89200),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: EdgeInsets.symmetric(
                    horizontal: responsive.scaled(16),
                    vertical: responsive.scaled(12),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(responsive.scaled(10)),
                  ),
                ),
                child: Text(
                  'Securely Pay ${_amount(widget.totalFare)}',
                  style: TextStyle(
                    fontSize: responsive.scaled(13),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              );

              if (compact) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total ${_amount(widget.totalFare)}',
                      style: TextStyle(
                        color: const Color(0xFF111827),
                        fontSize: responsive.scaled(24) * 0.7,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: responsive.scaled(8)),
                    SizedBox(width: double.infinity, child: payButton),
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(
                    child: Text(
                      'Total ${_amount(widget.totalFare)}',
                      style: TextStyle(
                        color: const Color(0xFF111827),
                        fontSize: responsive.scaled(24) * 0.7,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  payButton,
                ],
              );
            },
          ),
        ),
      );

  String _paymentMethodCode() {
    switch (_selectedMode) {
      case _PaymentMode.razorpay:
        return 'RAZORPAY';
      case _PaymentMode.upi:
        return 'UPI';
      case _PaymentMode.qr:
        return 'QR';
      case _PaymentMode.savedCards:
      case _PaymentMode.card:
        return 'CARD';
      case _PaymentMode.netBanking:
        return 'NET_BANKING';
      case _PaymentMode.wallet:
        return 'WALLET';
      case _PaymentMode.emi:
        return 'EMI';
      case _PaymentMode.payLater:
        return 'PAY_LATER';
      case _PaymentMode.cash:
        return 'CASH';
    }
  }

  Future<void> _continuePayment() async {
    if (_selectedMode == _PaymentMode.cash) {
      await _showPaymentSuccessDialog();
      return;
    }

    if (!mounted) return;
    final successScreen = HolidayPaymentConfirmationScreen(
      pickupLocation: widget.pickupLocation,
      dropLocation: widget.dropLocation,
      rideTitle: widget.rideTitle,
      tripDate: widget.tripDate,
      tripTime: widget.tripTime,
      totalFare: widget.totalFare,
    );

    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => CommonPaymentMethodScreen(
          paymentMethod: _paymentMethodCode(),
          amount: widget.totalFare.toString(),
          bookingType: 'holiday',
          journeyDetails: '${widget.pickupLocation} to ${widget.dropLocation}',
          successScreen: successScreen,
        ),
      ),
    );
  }

  Future<void> _showPaymentSuccessDialog() async {
    if (!mounted) return;
    final confirmed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => HolidayPaymentConfirmationScreen(
          pickupLocation: widget.pickupLocation,
          dropLocation: widget.dropLocation,
          rideTitle: widget.rideTitle,
          tripDate: widget.tripDate,
          tripTime: widget.tripTime,
          totalFare: widget.totalFare,
        ),
      ),
    );

    if (!mounted || confirmed != true) return;
    Navigator.pop(context, true);
  }

  Widget _tagPill(HolidayResponsiveUtils responsive, String label) => Container(
        padding: EdgeInsets.symmetric(
          horizontal: responsive.scaled(8),
          vertical: responsive.scaled(4),
        ),
        decoration: BoxDecoration(
          color: const Color(0xFFF8EFD8),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: const Color(0xFF8B6500),
            fontSize: responsive.scaled(11.5),
            fontWeight: FontWeight.w700,
          ),
        ),
      );

  Widget _divider() => const Divider(height: 1, color: Color(0xFFE5E7EB));

  String _timeText() {
    final minutes = (_secondsRemaining ~/ 60).toString().padLeft(2, '0');
    final seconds = (_secondsRemaining % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  String _amount(int value) {
    final format = NumberFormat('#,##0', 'en_IN');
    return 'Rs ${format.format(value)}';
  }
}

class HolidayPaymentConfirmationScreen extends StatelessWidget {
  const HolidayPaymentConfirmationScreen({
    super.key,
    required this.pickupLocation,
    required this.dropLocation,
    required this.rideTitle,
    required this.tripDate,
    required this.tripTime,
    required this.totalFare,
  });

  final String pickupLocation;
  final String dropLocation;
  final String rideTitle;
  final DateTime tripDate;
  final TimeOfDay tripTime;
  final int totalFare;

  static const String _bookingId = '3b21b9ff-c4ca-4846-81e0-db398c00fbe7';
  static const String _driverName = 'Assigned Driver';
  static const String _driverPhone = '+91 9811198111';
  static const String _vehicleNumber = 'DL 1C AB 1234';

  @override
  Widget build(BuildContext context) {
    final responsive = HolidayResponsiveUtils.of(context);
    final edge = responsive.horizontalPadding;
    final maxWidth = responsive.isDesktop ? 560.0 : double.infinity;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        Navigator.pop(context, true);
      },
      child: Scaffold(
        backgroundColor: HolidayAppTheme.pageBackground,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  edge,
                  responsive.scaled(22),
                  edge,
                  responsive.scaled(22),
                ),
                children: [
                  _successBadge(responsive),
                  SizedBox(height: responsive.scaled(18)),
                  Text(
                    'Payment and booking confirmed!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: const Color(0xFF111827),
                      fontSize: responsive.scaled(24),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: responsive.scaled(8)),
                  Text(
                    'Your ride details have been emailed. Show this to your driver at pickup.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: const Color(0xFF334155),
                      fontSize: responsive.scaled(14),
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                    ),
                  ),
                  SizedBox(height: responsive.scaled(28)),
                  _detailsCard(context, responsive),
                  SizedBox(height: responsive.scaled(22)),
                  _actionButtons(context, responsive),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _successBadge(HolidayResponsiveUtils responsive) => Center(
        child: SizedBox(
          width: responsive.scaled(96),
          height: responsive.scaled(96),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: responsive.scaled(86),
                height: responsive.scaled(86),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7DA),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: HolidayAppTheme.primaryGold.withValues(alpha: 0.38),
                    width: 2,
                  ),
                ),
                child: Icon(
                  Icons.local_taxi_outlined,
                  color: const Color(0xFF0F4A3C),
                  size: responsive.scaled(38),
                ),
              ),
              Positioned(
                right: responsive.scaled(2),
                bottom: responsive.scaled(12),
                child: Container(
                  width: responsive.scaled(32),
                  height: responsive.scaled(32),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x16000000),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.check_rounded,
                    color: const Color(0xFF2F9E44),
                    size: responsive.scaled(22),
                  ),
                ),
              ),
            ],
          ),
        ),
      );

  Widget _detailsCard(BuildContext context, HolidayResponsiveUtils responsive) {
    final tripDateText = DateFormat('dd MMM yyyy').format(tripDate);
    final tripTimeText = tripTime.format(context);
    final guests = '2 Adults, 0 Children';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(responsive.scaled(14)),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _detailRow(
            responsive,
            'Booking ID',
            _bookingId,
            valueColor: HolidayAppTheme.primaryGoldDark,
            valueBackground: const Color(0xFFFCF8EA),
          ),
          _divider(),
          _detailRow(responsive, 'Driver Name', _driverName),
          _divider(),
          _detailRow(
            responsive,
            'Driver Rating',
            'star 4.8 / 5',
            valueColor: const Color(0xFF111827),
          ),
          _divider(),
          _detailRow(responsive, 'Car Type', rideTitle),
          _divider(),
          _detailRow(responsive, 'Car Plate', _vehicleNumber),
          _divider(),
          _detailRow(responsive, 'Pickup Location', pickupLocation),
          _divider(),
          _detailRow(responsive, 'Destination', dropLocation),
          _divider(),
          _detailRow(responsive, 'Pickup Time', '$tripDateText, $tripTimeText'),
          _divider(),
          _detailRow(responsive, 'Guests', guests),
          _divider(),
          _detailRow(
            responsive,
            'Contact Driver',
            'Call / Message',
            underlined: true,
            onTap: () => _showInfo(context, 'Driver contact: $_driverPhone'),
          ),
          _divider(),
          _detailRow(
            responsive,
            'Amount Paid',
            _amount(totalFare),
            valueColor: HolidayAppTheme.primaryGoldDark,
            valueSizeBoost: 2,
          ),
          _divider(),
          _detailRow(
            responsive,
            'Status',
            'Confirmed',
            valueColor: const Color(0xFF15803D),
            valueBackground: const Color(0xFFE8F8ED),
            compactValue: true,
          ),
        ],
      ),
    );
  }

  Widget _detailRow(
    HolidayResponsiveUtils responsive,
    String label,
    String value, {
    Color valueColor = const Color(0xFF111827),
    Color? valueBackground,
    bool underlined = false,
    bool compactValue = false,
    double valueSizeBoost = 0,
    VoidCallback? onTap,
  }) {
    final valueText = value == 'star 4.8 / 5' ? '4.8 / 5' : value;
    final valueWidget = Text(
      valueText,
      textAlign: TextAlign.right,
      maxLines: value.length > 28 ? 2 : 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: valueColor,
        fontSize: responsive.scaled(14 + valueSizeBoost),
        fontWeight: FontWeight.w800,
        decoration: underlined ? TextDecoration.underline : null,
      ),
    );

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: responsive.scaled(10),
          vertical: responsive.scaled(10),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: responsive.scaled(116),
              child: Text(
                label,
                style: TextStyle(
                  color: const Color(0xFF111827),
                  fontSize: responsive.scaled(13.5),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: Container(
                  constraints:
                      compactValue ? null : const BoxConstraints(minWidth: 0),
                  padding: valueBackground == null
                      ? EdgeInsets.zero
                      : EdgeInsets.symmetric(
                          horizontal: responsive.scaled(10),
                          vertical: responsive.scaled(6),
                        ),
                  decoration: valueBackground == null
                      ? null
                      : BoxDecoration(
                          color: valueBackground,
                          borderRadius:
                              BorderRadius.circular(responsive.scaled(18)),
                        ),
                  child: value == 'star 4.8 / 5'
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.star_rounded,
                              color: const Color(0xFFFFC107),
                              size: responsive.scaled(18),
                            ),
                            SizedBox(width: responsive.scaled(3)),
                            valueWidget,
                          ],
                        )
                      : valueWidget,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionButtons(
      BuildContext context, HolidayResponsiveUtils responsive) {
    final shareText = 'Holiday booking confirmed\n'
        'Booking ID: $_bookingId\n'
        'Pickup: $pickupLocation\n'
        'Drop: $dropLocation\n'
        'Ride: $rideTitle\n'
        'Date: ${DateFormat('dd MMM yyyy').format(tripDate)}\n'
        'Time: ${tripTime.format(context)}\n'
        'Amount Paid: ${_amount(totalFare)}';

    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 380;
            final viewRoute = _confirmationButton(
              responsive: responsive,
              label: 'View Route',
              color: const Color(0xFF1E88E5),
              onTap: () => _showInfo(context, 'Route view is ready.'),
            );
            final share = _confirmationButton(
              responsive: responsive,
              label: 'Share Ride Details',
              color: const Color(0xFF2E7D32),
              onTap: () => showHolidayShareTripDialog(
                context: context,
                shareText: shareText,
                trackingLink: _trackingLink(),
                recipientName: _driverName,
                recipientRole: 'Holiday Trip',
              ),
            );

            if (compact) {
              return Column(
                children: [
                  SizedBox(width: double.infinity, child: viewRoute),
                  SizedBox(height: responsive.scaled(10)),
                  SizedBox(width: double.infinity, child: share),
                ],
              );
            }

            return Row(
              children: [
                Expanded(child: viewRoute),
                SizedBox(width: responsive.scaled(12)),
                Expanded(child: share),
              ],
            );
          },
        ),
        SizedBox(height: responsive.scaled(12)),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () =>
                Navigator.popUntil(context, (route) => route.isFirst),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF111111),
              foregroundColor: Colors.white,
              elevation: 0,
              padding: EdgeInsets.symmetric(vertical: responsive.scaled(15)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(responsive.scaled(22)),
              ),
            ),
            child: Text(
              'Back to Home',
              style: TextStyle(
                fontSize: responsive.scaled(14),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _confirmationButton({
    required HolidayResponsiveUtils responsive,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) =>
      ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: EdgeInsets.symmetric(vertical: responsive.scaled(14)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(responsive.scaled(22)),
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: responsive.scaled(13.5),
            fontWeight: FontWeight.w800,
          ),
        ),
      );

  Widget _divider() => const Divider(height: 1, color: Color(0xFFE5E7EB));

  void _showInfo(BuildContext context, String message) {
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

  String _trackingLink() {
    final tripKey = DateFormat('yyyyMMddHHmm').format(
      DateTime(
        tripDate.year,
        tripDate.month,
        tripDate.day,
        tripTime.hour,
        tripTime.minute,
      ),
    );
    return 'https://cognexiai-safar.app/Holiday/track/$tripKey';
  }

  String _amount(int value) {
    final format = NumberFormat('#,##0', 'en_IN');
    return 'Rs ${format.format(value)}';
  }
}
