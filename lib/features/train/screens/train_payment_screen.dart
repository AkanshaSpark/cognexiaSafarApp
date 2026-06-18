import 'package:flutter/material.dart';
import 'package:cognexiai_safar/features/train/models/train_booking_model.dart';
import 'package:cognexiai_safar/features/train/services/train_booking_service.dart';
import 'package:cognexiai_safar/features/train/models/train_fare_option.dart';
import 'package:cognexiai_safar/features/train/models/train_model.dart';
import 'package:cognexiai_safar/features/train/models/train_search_query.dart';
import 'package:cognexiai_safar/features/train/screens/train_booking_confirmation_screen.dart';
import 'package:cognexiai_safar/shared/widgets/common_payment_method_screen.dart';

class TrainPaymentScreen extends StatefulWidget {
  const TrainPaymentScreen({
    super.key,
    required this.train,
    required this.selectedFare,
    required this.boardingStation,
    required this.query,
    required this.travellers,
    required this.totalAmount,
  });

  final TrainModel train;
  final TrainFareOption selectedFare;
  final String boardingStation;
  final TrainSearchQuery query;
  final List<TravellerInfo> travellers;
  final double totalAmount;

  @override
  State<TrainPaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<TrainPaymentScreen> {
  String _selectedMethod = 'upi';
  bool _isPaying = false;

  Future<void> _pay() async {
    setState(() => _isPaying = true);

    final booking = TrainBookingService.instance.createBooking(
      train: widget.train,
      selectedFare: widget.selectedFare,
      boardingStation: widget.boardingStation,
      query: widget.query,
      travellers: widget.travellers,
    );

    if (!mounted) return;
    setState(() => _isPaying = false);

    final method = switch (_selectedMethod) {
      'razorpay' => 'RAZORPAY',
      'qr' => 'QR',
      'card' => 'CARD',
      'netbanking' => 'NET_BANKING',
      'wallet' => 'WALLET',
      'emi' => 'EMI',
      'paylater' => 'PAY_LATER',
      _ => 'UPI',
    };

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CommonPaymentMethodScreen(
          paymentMethod: method,
          amount: widget.totalAmount.toStringAsFixed(0),
          bookingType: 'train',
          journeyDetails:
              '${widget.query.fromStation} -> ${widget.query.toStation}',
          successScreen: TrainBookingConfirmationScreen(booking: booking),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF7F2),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Payment',
          style: TextStyle(
            color: Color(0xFF1A2340),
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Amount Card ──
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFF8C42),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total Amount',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '₹${widget.totalAmount.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'Choose Payment Method',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A2340),
            ),
          ),
          const SizedBox(height: 12),

          _PayMethodTile(
            selected: _selectedMethod == 'razorpay',
            icon: Icons.verified_user_outlined,
            title: 'Razorpay Checkout',
            subtitle: 'UPI, cards, wallets, EMI and pay later',
            onTap: () => setState(() => _selectedMethod = 'razorpay'),
          ),

          _PayMethodTile(
            selected: _selectedMethod == 'upi',
            icon: Icons.qr_code,
            title: 'UPI',
            subtitle: 'UPI ID, GPay, PhonePe, Paytm, BHIM',
            onTap: () => setState(() => _selectedMethod = 'upi'),
          ),

          _PayMethodTile(
            selected: _selectedMethod == 'qr',
            icon: Icons.qr_code_2,
            title: 'Scan / QR Code',
            subtitle: 'Show QR, copy link or share QR',
            onTap: () => setState(() => _selectedMethod = 'qr'),
          ),

          _PayMethodTile(
            selected: _selectedMethod == 'netbanking',
            icon: Icons.account_balance,
            title: 'Net Banking',
            subtitle: 'All major banks supported',
            onTap: () => setState(() => _selectedMethod = 'netbanking'),
          ),

          _PayMethodTile(
            selected: _selectedMethod == 'card',
            icon: Icons.credit_card,
            title: 'Credit / Debit Card',
            subtitle: 'Visa, Mastercard, RuPay',
            onTap: () => setState(() => _selectedMethod = 'card'),
          ),

          _PayMethodTile(
            selected: _selectedMethod == 'wallet',
            icon: Icons.account_balance_wallet,
            title: 'Wallets',
            subtitle: 'Paytm, Mobikwik, Amazon Pay',
            onTap: () => setState(() => _selectedMethod = 'wallet'),
          ),

          _PayMethodTile(
            selected: _selectedMethod == 'emi',
            icon: Icons.payments_outlined,
            title: 'EMI Options',
            subtitle: 'Monthly instalment plans',
            onTap: () => setState(() => _selectedMethod = 'emi'),
          ),

          _PayMethodTile(
            selected: _selectedMethod == 'paylater',
            icon: Icons.schedule_outlined,
            title: 'Pay Later',
            subtitle: 'Simpl, LazyPay and postpaid partners',
            onTap: () => setState(() => _selectedMethod = 'paylater'),
          ),

          const SizedBox(height: 20),

          _buildPaymentNotice(),
          const SizedBox(height: 20),

          // ── Pay Button ──
          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: _isPaying ? null : _pay,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF8C42),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isPaying
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(
                      'Pay ₹${widget.totalAmount.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= SECTIONS =================

  Widget _buildPaymentNotice() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _box(),
      child: const Row(
        children: [
          Icon(Icons.info_outline, color: Color(0xFFFF8C42)),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Secure checkout supports Razorpay, UPI scanner, QR, cards, wallets, EMI and pay later.',
              style: TextStyle(
                color: Color(0xFF1A2340),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _box() => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      );
}

// ================= CUSTOM TILE =================

class _PayMethodTile extends StatelessWidget {
  const _PayMethodTile({
    required this.selected,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final bool selected;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? const Color(0xFFFF8C42) : const Color(0xFFDDE6F8),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFFFF8C42)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title),
                  Text(subtitle, style: const TextStyle(fontSize: 11)),
                ],
              ),
            ),
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: const Color(0xFFFF8C42),
            )
          ],
        ),
      ),
    );
  }
}
