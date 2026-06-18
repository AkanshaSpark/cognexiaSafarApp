// This screen is responsible for displaying the payment options for flight bookings.
// lib/screens/flight_payment_screen.dart

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'common_payment/common_payment_method_screen.dart';

class FlightPaymentScreen extends StatefulWidget {
  final String totalAmount;
  final String journeyDetails;
  final String airline;
  final String flightCode;
  final String from;
  final String to;
  final String departTime;
  final String arriveTime;
  final String duration;
  final String date;
  final String stops;
  final List<Map<String, String>> passengers;
  final Map<String, String> selectedAddons;

  const FlightPaymentScreen({
    super.key,
    required this.totalAmount,
    required this.journeyDetails,
    this.airline = 'Flight',
    this.flightCode = 'N/A',
    this.from = 'Origin',
    this.to = 'Destination',
    this.departTime = '--:--',
    this.arriveTime = '--:--',
    this.duration = '--',
    this.date = '',
    this.stops = 'Non-stop',
    this.passengers = const <Map<String, String>>[],
    this.selectedAddons = const <String, String>{},
  });

  @override
  State<FlightPaymentScreen> createState() => _FlightPaymentScreenState();
}

class _FlightPaymentScreenState extends State<FlightPaymentScreen> {
  String? _selectedPayment = 'upi';

  final List<Map<String, dynamic>> _paymentMethods = [
    {
      'id': 'razorpay',
      'title': 'Razorpay Checkout',
      'subtitle': 'UPI, cards, wallets, EMI and pay later',
      'icon': Icons.verified_user_outlined,
    },
    {
      'id': 'upi',
      'title': 'UPI',
      'subtitle': 'UPI ID, apps or scanner',
      'icon': Icons.account_balance_wallet_outlined,
    },
    {
      'id': 'qr',
      'title': 'Scan / QR Code',
      'subtitle': 'Show QR, copy link or share QR',
      'icon': Icons.qr_code_2_outlined,
    },
    {
      'id': 'card',
      'title': 'Credit / Debit Card',
      'subtitle': 'Visa, Mastercard, Rupay supported',
      'icon': Icons.credit_card_outlined,
    },
    {
      'id': 'netbanking',
      'title': 'Net Banking',
      'subtitle': 'Pay directly from your bank',
      'icon': Icons.account_balance_outlined,
    },
    {
      'id': 'wallet',
      'title': 'Wallets',
      'subtitle': 'Paytm, Mobikwik, Amazon Pay',
      'icon': Icons.account_balance_wallet_rounded,
    },
    {
      'id': 'emi',
      'title': 'EMI Options',
      'subtitle': 'Monthly instalment plans',
      'icon': Icons.payments_outlined,
    },
    {
      'id': 'paylater',
      'title': 'Pay Later',
      'subtitle': 'Simpl, LazyPay and postpaid partners',
      'icon': Icons.schedule_outlined,
    },
  ];

  String _normalizedAmount(String input) {
    final numeric = input.replaceAll(RegExp(r'[^0-9]'), '');
    return numeric.isEmpty ? '0' : numeric;
  }

  void _proceedToPaymentMethod() {
    if (_selectedPayment == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a payment method')),
      );
      return;
    }

    final paymentMethod = switch (_selectedPayment) {
      'razorpay' => 'RAZORPAY',
      'qr' => 'QR',
      'card' => 'CARD',
      'netbanking' => 'NET_BANKING',
      'wallet' => 'WALLET',
      'emi' => 'EMI',
      'paylater' => 'PAY_LATER',
      _ => 'UPI',
    };

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CommonPaymentMethodScreen(
          paymentMethod: paymentMethod,
          amount: _normalizedAmount(widget.totalAmount),
          bookingType: 'flight',
          journeyDetails: widget.journeyDetails,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F7FC),
      appBar: AppBar(
        title: const Text('Flight Payment'),
        backgroundColor: FlightBrandColors.primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      bottomNavigationBar: _buildBottomCta(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSummaryCard(),
            const SizedBox(height: 20),
            const Text(
              'Select Payment Method',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            ..._paymentMethods.map((method) => _paymentMethodCard(method)),
            const SizedBox(height: 12),
            _buildTrustSection(),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Booking Summary',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.flight_rounded,
                color: FlightBrandColors.primaryBlue,
                size: 16,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  widget.journeyDetails,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.blueGrey.shade600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Passengers: ${widget.passengers.length}',
            style: TextStyle(
              color: Colors.blueGrey.shade600,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Divider(height: 24),
          _summaryRow('Total Amount', widget.totalAmount, true),
        ],
      ),
    );
  }

  Widget _paymentMethodCard(Map<String, dynamic> method) {
    final isSelected = _selectedPayment == method['id'];

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPayment = method['id'] as String;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected
              ? FlightBrandColors.primaryBlue.withValues(alpha: 0.08)
              : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? FlightBrandColors.primaryBlue
                : const Color(0xFFDCE7F5),
            width: isSelected ? 1.8 : 1.2,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: isSelected
                    ? FlightBrandColors.primaryBlue.withValues(alpha: 0.14)
                    : const Color(0xFFEFF5FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                method['icon'] as IconData,
                color: FlightBrandColors.primaryBlue,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    method['title'] as String,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: isSelected
                          ? FlightBrandColors.primaryBlue
                          : AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    method['subtitle'] as String,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.blueGrey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              isSelected
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: isSelected
                  ? FlightBrandColors.primaryBlue
                  : Colors.blueGrey.shade300,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrustSection() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFDCE7F5)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.lock_rounded,
            color: FlightBrandColors.primaryBlue,
            size: 18,
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              '100% Secure Payments',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.green.shade200),
            ),
            child: Text(
              'SSL Secured',
              style: TextStyle(
                color: Colors.green.shade700,
                fontWeight: FontWeight.w700,
                fontSize: 11,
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
            blurRadius: 16,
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
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total Amount',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.totalAmount,
                    style: const TextStyle(
                      fontSize: 21,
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
                onPressed: _proceedToPaymentMethod,
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  backgroundColor: FlightBrandColors.primaryBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Proceed to Payment',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value, bool isBold) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isBold ? 16 : 14,
            fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
            color: isBold ? AppTheme.textPrimary : AppTheme.textSecondary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isBold ? 16 : 14,
            fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
            color:
                isBold ? FlightBrandColors.primaryBlue : AppTheme.textPrimary,
          ),
        ),
      ],
    );
  }
}
