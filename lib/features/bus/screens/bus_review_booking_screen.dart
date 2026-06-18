import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'bus_booking_draft.dart';
import 'bus_payment_options_screen.dart';

class BusReviewBookingScreen extends StatelessWidget {
  final BusBookingDraft draft;

  const BusReviewBookingScreen({super.key, required this.draft});

  static const Color _pageBg = Color(0xFFF5F6F8);
  static const Color _cardBg = Color(0xFFFFFFFF);
  static const Color _divider = Color(0xFFE6E6E6);

  @override
  Widget build(BuildContext context) {
    String safeText(dynamic value, {String fallback = ''}) {
      if (value == null) return fallback;
      final text = value.toString().trim();
      return text.isEmpty ? fallback : text;
    }

    final routeTextOrigin =
        draft.origin.trim().isEmpty ? 'Origin' : draft.origin;
    final routeTextDestination =
        draft.destination.trim().isEmpty ? 'Destination' : draft.destination;
    final journeyDateText =
        draft.journeyDate.trim().isEmpty
            ? 'Date unavailable'
            : draft.journeyDate;
    final boardingName = safeText(
      draft.boardingPoint['name'],
      fallback: 'Boarding Point',
    );
    final boardingAddress = safeText(draft.boardingPoint['address']);
    final boardingTime = safeText(draft.boardingPoint['time']);
    final droppingName = safeText(
      draft.droppingPoint['name'],
      fallback: 'Dropping Point',
    );
    final droppingTime = safeText(draft.droppingPoint['time']);
    final busName =
        draft.busName.trim().isEmpty ? 'Bus Service' : draft.busName;
    final busType = draft.busType.trim().isEmpty ? 'Regular' : draft.busType;
    final seatText =
        draft.selectedSeats.isEmpty
            ? '-'
            : draft.selectedSeats.map(busSeatLabel).join(', ');

    return Scaffold(
      backgroundColor: _pageBg,
      appBar: AppBar(
        title: const Text(
          'Review Your Booking Details',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
        children: [
          _section(
            title: 'Route Summary',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$routeTextOrigin  ->  $routeTextDestination',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  journeyDateText,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Duration: Approx. 4h 30m',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          _section(
            title: 'Boarding Details',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  boardingName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$boardingAddress  |  $boardingTime',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Drop: $droppingName  |  $droppingTime',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          _section(
            title: 'Bus Details',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  busName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  busType,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Seats: $seatText',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () {
                    showDialog<void>(
                      context: context,
                      builder:
                          (_) => AlertDialog(
                            title: const Text('Cancellation Policy'),
                            content: const Text(
                              'Cancellation charges as per operator policy.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('OK'),
                              ),
                            ],
                          ),
                    );
                  },
                  child: const Text(
                    'View Cancellation Policy',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          _section(
            title: 'Pricing Details',
            child: Column(
              children: [
                _priceRow('Basic Fare', draft.basicFare),
                const SizedBox(height: 8),
                _priceRow('Taxes / Fees', draft.taxesAndFees),
                const SizedBox(height: 8),
                if (draft.savings > 0) ...[
                  _priceRow('Savings / Cashback', -draft.savings),
                  const SizedBox(height: 8),
                ],
                const Divider(color: _divider),
                const SizedBox(height: 8),
                _priceRow('Net Payable', draft.netPayable, highlight: true),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        color: _cardBg,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'By proceeding, you agree to fare rules, terms and privacy policy.',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BusPaymentOptionsScreen(draft: draft),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'PROCEED TO PAY Rs ${draft.netPayable}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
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

  Widget _section({required String title, required Widget child}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _priceRow(String label, int amount, {bool highlight = false}) {
    final positive = amount >= 0;
    final amountText = '${positive ? '' : '-'}Rs ${amount.abs()}';
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: highlight ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
        Text(
          amountText,
          style: TextStyle(
            fontSize: 14,
            fontWeight: highlight ? FontWeight.w700 : FontWeight.w400,
            color: highlight ? AppTheme.primaryColor : Colors.black87,
          ),
        ),
      ],
    );
  }
}
