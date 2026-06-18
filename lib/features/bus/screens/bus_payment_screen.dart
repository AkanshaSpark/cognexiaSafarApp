import 'package:flutter/material.dart';
import '../../../shared/widgets/common_payment_method_screen.dart';
import 'bus_booking_confirmation_screen.dart';
import '../theme/app_theme.dart';
import '../services/booking_store.dart';

class BusPaymentScreen extends StatefulWidget {
  final String totalAmount;
  final String journeyDetails;

  const BusPaymentScreen({
    super.key,
    required this.totalAmount,
    required this.journeyDetails,
  });

  @override
  State<BusPaymentScreen> createState() => _BusPaymentScreenState();
}

class _BusPaymentScreenState extends State<BusPaymentScreen> {
  String _selectedPayment = 'upi';

  List<String> _routeParts() {
    final parts = widget.journeyDetails
        .split(RegExp(r'->|→|â†’'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    if (parts.length >= 2) return [parts.first, parts.last];
    return [widget.journeyDetails, widget.journeyDetails];
  }

  final List<Map<String, dynamic>> _paymentMethods = [
    {
      'id': 'razorpay',
      'title': 'Razorpay Checkout',
      'subtitle': 'UPI, cards, wallets, EMI and pay later',
      'icon': Icons.verified_user_outlined,
    },
    {
      'id': 'upi',
      'title': 'UPI Payment',
      'subtitle': 'UPI ID, apps, scanner and QR',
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
      'subtitle': 'Visa, Mastercard, Rupay',
      'icon': Icons.credit_card_outlined,
    },
    {
      'id': 'netbanking',
      'title': 'Net Banking',
      'subtitle': 'All major banks supported',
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
      'subtitle': 'Monthly instalments',
      'icon': Icons.payments_outlined,
    },
    {
      'id': 'paylater',
      'title': 'Pay Later',
      'subtitle': 'Simpl, LazyPay and postpaid partners',
      'icon': Icons.schedule_outlined,
    },
    {
      'id': 'counter',
      'title': 'Pay at Counter',
      'subtitle': 'Pay cash at counter',
      'icon': Icons.money_outlined,
    },
  ];

  void showSnack(String msg) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;

    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FF),
      appBar: AppBar(
        title: const Text('Bus Payment'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Order Summary
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withValues(alpha: 0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Order Summary',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(
                              Icons.directions_bus_rounded,
                              color: AppTheme.primaryColor,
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
                        const Divider(height: 24),
                        _buildSummaryRow('Bus Fare', widget.totalAmount),
                        const Divider(height: 24),
                        _buildSummaryRow(
                          'Total Amount',
                          widget.totalAmount,
                          isBold: true,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    'Select Payment Method',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),

                  const SizedBox(height: 16),

                  ..._paymentMethods.map((method) {
                    final isSelected = _selectedPayment == method['id'];

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedPayment = method['id'];
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.primaryColor
                                : Colors.grey.shade200,
                            width: isSelected ? 2 : 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withValues(alpha: 0.05),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Icon(
                              method['icon'],
                              color: isSelected
                                  ? AppTheme.primaryColor
                                  : AppTheme.textSecondary,
                              size: 28,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    method['title'],
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: isSelected
                                          ? AppTheme.primaryColor
                                          : AppTheme.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    method['subtitle'],
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.textSecondary,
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
                                  ? AppTheme.primaryColor
                                  : AppTheme.textSecondary,
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  final route = _routeParts();
                  final pnr =
                      'BUS${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
                  BookingStore.addBooking({
                    'pnr': pnr,
                    'from': route[0],
                    'to': route[1],
                    'date': DateTime.now().toString().split('.').first,
                    'bus': 'Bus',
                    'seat': '-',
                    'amount': widget.totalAmount,
                    'status': 'Confirmed',
                  });
                  if (_selectedPayment == 'counter') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BusBookingConfirmationScreen(
                          journeyDetails: widget.journeyDetails,
                          totalAmount: widget.totalAmount,
                          referenceNumber: pnr,
                        ),
                      ),
                    );
                    return;
                  }
                  final method = switch (_selectedPayment) {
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
                        paymentMethod: method,
                        amount: widget.totalAmount,
                        bookingType: 'bus',
                        journeyDetails: widget.journeyDetails,
                        successScreen: BusBookingConfirmationScreen(
                          journeyDetails: widget.journeyDetails,
                          totalAmount: widget.totalAmount,
                          referenceNumber: pnr,
                        ),
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Pay ${widget.totalAmount}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String amount, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isBold ? 16 : 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: isBold ? AppTheme.textPrimary : AppTheme.textSecondary,
          ),
        ),
        Text(
          amount,
          style: TextStyle(
            fontSize: isBold ? 16 : 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: isBold ? AppTheme.primaryColor : AppTheme.textPrimary,
          ),
        ),
      ],
    );
  }
}
