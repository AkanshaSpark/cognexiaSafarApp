import 'package:cognexiai_safar/features/hotel/models/hotel_model.dart';
import 'package:cognexiai_safar/features/hotel/screens/hotel_booking_receipt_screen.dart';
import 'package:cognexiai_safar/features/hotel/services/hotel_payment_service.dart';
import 'package:cognexiai_safar/features/hotel/theme/hotel_app_theme.dart';
import 'package:cognexiai_safar/shared/widgets/common_payment_method_screen.dart';
import 'package:flutter/material.dart';

class PaymentSelectionScreen extends StatelessWidget {
  final HotelBooking booking;

  const PaymentSelectionScreen({super.key, required this.booking});

  static const List<_HotelPaymentMethod> _methods = [
    _HotelPaymentMethod(
      code: 'RAZORPAY',
      title: 'Razorpay Checkout',
      subtitle: 'UPI, cards, wallets, EMI and pay later',
      icon: Icons.verified_user_outlined,
      recommended: true,
    ),
    _HotelPaymentMethod(
      code: 'UPI',
      title: 'UPI Payment',
      subtitle: 'UPI ID, apps, scanner and QR',
      icon: Icons.account_balance_wallet_outlined,
    ),
    _HotelPaymentMethod(
      code: 'QR',
      title: 'Scan / QR Code',
      subtitle: 'Show QR, open UPI app, copy or share QR link',
      icon: Icons.qr_code_2_outlined,
    ),
    _HotelPaymentMethod(
      code: 'CARD',
      title: 'Credit / Debit Card',
      subtitle: 'Visa, Mastercard and RuPay supported',
      icon: Icons.credit_card_outlined,
    ),
    _HotelPaymentMethod(
      code: 'NET_BANKING',
      title: 'Net Banking',
      subtitle: 'Pay directly from your bank',
      icon: Icons.account_balance_outlined,
    ),
    _HotelPaymentMethod(
      code: 'WALLET',
      title: 'Wallets',
      subtitle: 'Paytm, Mobikwik, Amazon Pay and Freecharge',
      icon: Icons.account_balance_wallet_rounded,
    ),
    _HotelPaymentMethod(
      code: 'EMI',
      title: 'EMI Options',
      subtitle: 'Choose a monthly instalment plan',
      icon: Icons.payments_outlined,
    ),
    _HotelPaymentMethod(
      code: 'PAY_LATER',
      title: 'Pay Later',
      subtitle: 'Simpl, LazyPay and postpaid partners',
      icon: Icons.schedule_outlined,
    ),
  ];

  void _openPayment(BuildContext context, _HotelPaymentMethod method) {
    Navigator.push(
      context,
      _hotelFlowRoute(
        CommonPaymentMethodScreen(
          paymentMethod: method.code,
          amount: booking.totalPrice.toStringAsFixed(0),
          bookingType: 'hotel',
          journeyDetails: booking.hotel.name,
          successScreenBuilder: (_) {
            final paidBooking = HotelPaymentService.confirmPayment(
              booking: booking,
              paymentMethod: method.title,
              paymentId: method.code == 'RAZORPAY'
                  ? HotelPaymentService.generatePaymentId()
                  : null,
              orderId: HotelPaymentService.generateOrderId(),
            );
            return HotelBookingReceiptScreen(
              booking: paidBooking,
              bookingId: paidBooking.bookingId,
              bookingDate: DateTime.now(),
              paymentMethod: paidBooking.paymentMethod ?? method.title,
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Select Payment'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _AmountHeader(booking: booking),
          const SizedBox(height: 18),
          const Text(
            'Payment Methods',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 12),
          ..._methods.map(
            (method) => _PaymentMethodCard(
              method: method,
              onTap: () => _openPayment(context, method),
            ),
          ),
          const SizedBox(height: 12),
          _TrustCard(),
        ],
      ),
    );
  }
}

class _AmountHeader extends StatelessWidget {
  final HotelBooking booking;

  const _AmountHeader({required this.booking});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(),
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: AppColors.circleBg,
            foregroundColor: AppColors.iconColor,
            child: Icon(Icons.lock_outline),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pay Rs. ${booking.totalPrice.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  booking.hotel.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentMethodCard extends StatelessWidget {
  final _HotelPaymentMethod method;
  final VoidCallback onTap;

  const _PaymentMethodCard({required this.method, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: _cardDecoration(),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.circleBg,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(method.icon, color: AppColors.iconColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            method.title,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        if (method.recommended) ...[
                          const SizedBox(width: 8),
                          const _Badge(text: 'Recommended'),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      method.subtitle,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.chevron_right_rounded, color: AppColors.iconColor),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrustCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: _cardDecoration(),
      child: Row(
        children: [
          Icon(Icons.lock_rounded, color: AppColors.iconColor, size: 18),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Secure checkout with QR sharing, scanner, Razorpay and encrypted payment methods.',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String text;

  const _Badge({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.iconColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: AppColors.iconColor,
          fontSize: 10,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _HotelPaymentMethod {
  final String code;
  final String title;
  final String subtitle;
  final IconData icon;
  final bool recommended;

  const _HotelPaymentMethod({
    required this.code,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.recommended = false,
  });
}

BoxDecoration _cardDecoration() {
  return BoxDecoration(
    color: AppColors.card,
    borderRadius: BorderRadius.circular(18),
    border: Border.all(color: AppColors.border),
    boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 10)],
  );
}

Route<T> _hotelFlowRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    pageBuilder: (_, __, ___) => page,
    transitionDuration: const Duration(milliseconds: 260),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    transitionsBuilder: (_, animation, __, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOut);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.04, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}
