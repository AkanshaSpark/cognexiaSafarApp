import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'flight_payment_screen.dart';

class FlightReviewScreen extends StatefulWidget {
  final String airline;
  final String flightCode;
  final String from;
  final String to;
  final String departTime;
  final String arriveTime;
  final String duration;
  final String date;
  final List<Map<String, String>> passengers;
  final Map<String, String> selectedAddons;
  final int baseFare;
  final int taxesAndFees;
  final int addonsTotal;

  const FlightReviewScreen({
    super.key,
    this.airline = 'IndiGo',
    this.flightCode = '6E 5312',
    this.from = 'DEL',
    this.to = 'BOM',
    this.departTime = '09:35',
    this.arriveTime = '11:55',
    this.duration = '2h 20m',
    this.date = 'Wed, 24 Apr',
    this.passengers = const <Map<String, String>>[
      <String, String>{'name': 'Rahul Sharma', 'type': 'Adult'},
    ],
    this.selectedAddons = const <String, String>{
      'seat': '12A',
      'meal': 'Veg',
      'baggage': '20kg',
    },
    this.baseFare = 4200,
    this.taxesAndFees = 980,
    this.addonsTotal = 500,
  });

  @override
  State<FlightReviewScreen> createState() => _FlightReviewScreenState();
}

class _FlightReviewScreenState extends State<FlightReviewScreen> {
  final TextEditingController _couponController = TextEditingController();

  static const Map<String, int> _couponDiscountMap = <String, int>{
    'FLY500': 500,
    'MEAL200': 200,
    'ICICI10': 750,
  };

  String? _appliedCoupon;
  int _discountAmount = 0;

  int get _subTotal => widget.baseFare + widget.taxesAndFees + widget.addonsTotal;
  int get _finalTotal => (_subTotal - _discountAmount).clamp(0, 99999999);

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  String _formatAmount(int amount) {
    const rupee = '\u20B9';
    final value = amount.toString();
    if (value.length <= 3) {
      return '$rupee$value';
    }

    final lastThree = value.substring(value.length - 3);
    String leading = value.substring(0, value.length - 3);
    final parts = <String>[];

    while (leading.length > 2) {
      parts.insert(0, leading.substring(leading.length - 2));
      leading = leading.substring(0, leading.length - 2);
    }

    if (leading.isNotEmpty) {
      parts.insert(0, leading);
    }

    return '$rupee${parts.join(',')},$lastThree';
  }

  void _applyCoupon([String? forcedCode]) {
    final code = (forcedCode ?? _couponController.text).trim().toUpperCase();
    final discount = _couponDiscountMap[code];

    if (discount == null) {
      _showSnack('Invalid coupon code');
      return;
    }

    if (code == 'MEAL200') {
      final meal = (widget.selectedAddons['meal'] ?? '').toLowerCase();
      if (meal.isEmpty || meal == 'not selected' || meal == 'no meal') {
        _showSnack('MEAL200 works only when a meal add-on is selected');
        return;
      }
    }

    setState(() {
      _couponController.text = code;
      _appliedCoupon = code;
      _discountAmount = discount > _subTotal ? _subTotal : discount;
    });

    _showSnack('Coupon applied successfully');
  }

  void _proceedToPayment() {
    final bookingDetails = <String, String>{
      'route': '${widget.from} -> ${widget.to}',
      'date': widget.date,
      'airline': widget.airline,
      'flightCode': widget.flightCode,
      'departureTime': widget.departTime,
      'arrivalTime': widget.arriveTime,
      'duration': widget.duration,
      'passengersCount': '${widget.passengers.length}',
      'seat': widget.selectedAddons['seat'] ?? 'Not selected',
      'meal': widget.selectedAddons['meal'] ?? 'Not selected',
      'baggage': widget.selectedAddons['baggage'] ?? 'Not selected',
      'baseFare': _formatAmount(widget.baseFare),
      'taxesAndFees': _formatAmount(widget.taxesAndFees),
      'addonsTotal': _formatAmount(widget.addonsTotal),
      'discount': _formatAmount(_discountAmount),
      'finalTotal': _formatAmount(_finalTotal),
      'appliedCoupon': _appliedCoupon ?? '',
    };

    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) => FlightPaymentScreen(
              totalAmount: _formatAmount(_finalTotal),
              journeyDetails: '${widget.from} -> ${widget.to}',
              airline: widget.airline,
              flightCode: widget.flightCode,
              from: widget.from,
              to: widget.to,
              departTime: widget.departTime,
              arriveTime: widget.arriveTime,
              duration: widget.duration,
              date: widget.date,
              passengers: widget.passengers,
              selectedAddons: bookingDetails,
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F7FC),
      appBar: AppBar(
        title: const Text('Review Booking'),
        backgroundColor: FlightBrandColors.primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      bottomNavigationBar: _buildBottomCta(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
        child: Column(
          children: [
            _buildJourneySummary(),
            const SizedBox(height: 12),
            _buildTravellerDetails(),
            const SizedBox(height: 12),
            _buildAddonsSummary(),
            const SizedBox(height: 12),
            _buildFareBreakdown(),
            const SizedBox(height: 12),
            _buildCouponSection(),
            const SizedBox(height: 12),
            _buildOfferBanner(),
          ],
        ),
      ),
    );
  }

  Widget _buildJourneySummary() {
    return _sectionCard(
      title: 'Journey Summary',
      icon: Icons.flight_takeoff_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${widget.from} \u2192 ${widget.to}',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            widget.date,
            style: TextStyle(
              fontSize: 12,
              color: Colors.blueGrey.shade600,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF7FBFF),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFDCE7F6)),
            ),
            child: Row(
              children: [
                const Icon(Icons.local_airport_rounded, color: FlightBrandColors.primaryBlue),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${widget.airline} • ${widget.flightCode}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${widget.departTime} - ${widget.arriveTime} (${widget.duration})',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.blueGrey.shade600,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTravellerDetails() {
    return _sectionCard(
      title: 'Traveller Details',
      icon: Icons.badge_outlined,
      child: Column(
        children:
            widget.passengers.map((passenger) {
              final name = passenger['name']?.trim().isNotEmpty == true
                  ? passenger['name']!.trim()
                  : 'Traveller';
              final type = passenger['type']?.trim().isNotEmpty == true
                  ? passenger['type']!.trim()
                  : 'Adult';
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9FCFF),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFDCE8F6)),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: FlightBrandColors.iconBackground,
                      child: const Icon(
                        Icons.person_rounded,
                        size: 18,
                        color: FlightBrandColors.primaryBlue,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        name,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: FlightBrandColors.primaryBlue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Text(
                        type,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: FlightBrandColors.primaryBlue,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
      ),
    );
  }

  Widget _buildAddonsSummary() {
    final seat = widget.selectedAddons['seat'] ?? 'Not selected';
    final meal = widget.selectedAddons['meal'] ?? 'Not selected';
    final baggage = widget.selectedAddons['baggage'] ?? 'Not selected';

    return _sectionCard(
      title: 'Add-ons Summary',
      icon: Icons.extension_rounded,
      child: Column(
        children: [
          _addonTile(Icons.event_seat_rounded, 'Seat', seat),
          const SizedBox(height: 8),
          _addonTile(Icons.restaurant_rounded, 'Meal', meal),
          const SizedBox(height: 8),
          _addonTile(Icons.luggage_rounded, 'Baggage', baggage),
        ],
      ),
    );
  }

  Widget _addonTile(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFDCE7F5)),
      ),
      child: Row(
        children: [
          Icon(icon, color: FlightBrandColors.primaryBlue, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.blueGrey.shade700,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFareBreakdown() {
    return _sectionCard(
      title: 'Fare Breakdown',
      icon: Icons.receipt_long_rounded,
      child: Column(
        children: [
          _fareRow('Base Fare', _formatAmount(widget.baseFare)),
          const SizedBox(height: 8),
          _fareRow('Taxes & Fees', _formatAmount(widget.taxesAndFees)),
          const SizedBox(height: 8),
          _fareRow('Add-ons Total', _formatAmount(widget.addonsTotal)),
          const SizedBox(height: 8),
          _fareRow(
            'Discount',
            _discountAmount == 0 ? '- ${_formatAmount(0)}' : '- ${_formatAmount(_discountAmount)}',
            valueColor: _discountAmount == 0 ? Colors.blueGrey.shade600 : Colors.green.shade700,
          ),
          const SizedBox(height: 8),
          Divider(color: Colors.grey.shade200),
          const SizedBox(height: 8),
          _fareRow(
            'Final Total',
            _formatAmount(_finalTotal),
            bold: true,
            valueColor: FlightBrandColors.primaryBlue,
          ),
        ],
      ),
    );
  }

  Widget _buildCouponSection() {
    return _sectionCard(
      title: 'Coupon / Offers',
      icon: Icons.local_offer_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _couponController,
                  textCapitalization: TextCapitalization.characters,
                  decoration: InputDecoration(
                    hintText: 'Enter coupon code',
                    filled: true,
                    fillColor: const Color(0xFFF7FAFF),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFD6E3F4)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: FlightBrandColors.primaryBlue),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: _applyCoupon,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: FlightBrandColors.primaryBlue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Apply', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Available Offers',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Colors.blueGrey.shade700,
            ),
          ),
          const SizedBox(height: 8),
          _offerCodeTile('FLY500', 'Get \u20B9500 OFF'),
          const SizedBox(height: 8),
          _offerCodeTile('MEAL200', 'Meal discount'),
          const SizedBox(height: 8),
          _offerCodeTile('ICICI10', 'Flat \u20B9750 OFF on card bookings'),
          if (_appliedCoupon != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Coupon Applied: $_appliedCoupon',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.green.shade800,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'You saved ${_formatAmount(_discountAmount)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.green.shade700,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _offerCodeTile(String code, String description) {
    return InkWell(
      onTap: () => _applyCoupon(code),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFDDE7F5)),
          gradient: const LinearGradient(
            colors: [Color(0xFFE3F2FD), Color(0xFFFFFFFF)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
        ),
        child: Row(
          children: [
            const Icon(Icons.local_offer_outlined, color: FlightBrandColors.primaryBlue, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '$code - $description',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
            Text(
              'Tap to apply',
              style: TextStyle(
                fontSize: 11,
                color: Colors.blueGrey.shade600,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOfferBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: const LinearGradient(
          colors: [Color(0xFFE3F2FD), Color(0xFFFFFFFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: const Color(0xFFCFE3FA)),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.credit_card_rounded, color: FlightBrandColors.primaryBlue),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Use ICICI Card & get 10% OFF',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomCta() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Final Total',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _formatAmount(_finalTotal),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: FlightBrandColors.primaryBlue,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
                child: ElevatedButton(
                  onPressed: _proceedToPayment,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: FlightBrandColors.primaryBlue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Proceed to Payment ${_formatAmount(_finalTotal)}',
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '(includes all taxes & add-ons)',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.white.withValues(alpha: 0.9),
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

  Widget _fareRow(
    String label,
    String value, {
    bool bold = false,
    Color? valueColor,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: bold ? 16 : 13,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              color: bold ? AppTheme.textPrimary : Colors.blueGrey.shade700,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: bold ? 17 : 13,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
            color: valueColor ?? AppTheme.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _sectionCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: FlightBrandColors.iconBackground,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: FlightBrandColors.primaryBlue),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}


