import 'package:flutter/material.dart';

import '../../../shared/widgets/common_payment_method_screen.dart';
import '../theme/app_theme.dart';
import 'bus_booking_confirmation_screen.dart';
import 'bus_booking_draft.dart';

class BusPaymentOptionsScreen extends StatelessWidget {
  final BusBookingDraft draft;

  const BusPaymentOptionsScreen({super.key, required this.draft});

  static const Color _pageBg = Color(0xFFF5F6F8);
  static const Color _cardBg = Color(0xFFFFFFFF);
  static const Color _divider = Color(0xFFE6E6E6);

  void _tapPayment(BuildContext context, String method) {
    final journeyDetails = '${draft.origin} -> ${draft.destination}';
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CommonPaymentMethodScreen(
          paymentMethod: method,
          amount: draft.netPayable.toString(),
          bookingType: 'bus',
          journeyDetails: journeyDetails,
          successScreen: BusBookingConfirmationScreen(
            journeyDetails: journeyDetails,
            totalAmount: 'Rs ${draft.netPayable}',
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageBg,
      appBar: AppBar(
        title: const Text(
          'Payment Options',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _cardBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Total Payable: Rs ${draft.netPayable}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 12),
          _section(
            context,
            title: 'UPI',
            children: [
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: const [
                  _ShortcutChip(label: 'GPay'),
                  _ShortcutChip(label: 'PhonePe'),
                  _ShortcutChip(label: 'Paytm'),
                ],
              ),
            ],
            onTap: () => _tapPayment(context, 'UPI'),
          ),
          _section(
            context,
            title: 'Razorpay Checkout',
            children: const [
              Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'UPI, cards, net banking, wallets, EMI and pay later',
                  style: TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ),
            ],
            onTap: () => _tapPayment(context, 'RAZORPAY'),
          ),
          _section(
            context,
            title: 'Scan / QR Code',
            children: const [
              Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'Show QR, open UPI app, copy or share QR link',
                  style: TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ),
            ],
            onTap: () => _tapPayment(context, 'QR'),
          ),
          _section(
            context,
            title: 'Debit/Credit Cards',
            children: const [],
            onTap: () => _tapPayment(context, 'CARD'),
          ),
          _section(
            context,
            title: 'Net Banking',
            children: const [],
            onTap: () => _tapPayment(context, 'NET_BANKING'),
          ),
          _section(
            context,
            title: 'EMI Options',
            children: const [],
            onTap: () => _tapPayment(context, 'EMI'),
          ),
          _section(
            context,
            title: 'Wallets',
            children: const [],
            onTap: () => _tapPayment(context, 'WALLET'),
          ),
          _section(
            context,
            title: 'Pay Later',
            children: const [],
            onTap: () => _tapPayment(context, 'PAY_LATER'),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _cardBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              children: [
                _TrustBadge(text: 'SSL Secure'),
                SizedBox(width: 8),
                _TrustBadge(text: 'PCI DSS'),
                SizedBox(width: 8),
                _TrustBadge(text: 'Encrypted'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'By paying, you agree to Terms, Privacy Policy and User Agreement.',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _section(
    BuildContext context, {
    required String title,
    required List<Widget> children,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
              if (children.isNotEmpty) ...children,
              if (children.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Divider(height: 1, color: _divider),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShortcutChip extends StatelessWidget {
  final String label;

  const _ShortcutChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE6E6E6)),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
      ),
    );
  }
}

class _TrustBadge extends StatelessWidget {
  final String text;

  const _TrustBadge({required this.text});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE6E6E6)),
        ),
        child: Center(
          child: Text(
            text,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}
