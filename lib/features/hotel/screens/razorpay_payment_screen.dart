import 'package:cognexiai_safar/features/hotel/models/hotel_model.dart';
import 'package:cognexiai_safar/features/hotel/screens/processing_payment_dialog.dart';
import 'package:cognexiai_safar/features/hotel/screens/payment_success_dialog.dart';
import 'package:cognexiai_safar/features/hotel/screens/hotel_booking_receipt_screen.dart';
import 'package:cognexiai_safar/features/hotel/services/hotel_payment_service.dart';
import 'package:cognexiai_safar/features/hotel/theme/hotel_app_theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

class RazorpayPaymentScreen extends StatefulWidget {
  final HotelBooking booking;

  const RazorpayPaymentScreen({super.key, required this.booking});

  @override
  State<RazorpayPaymentScreen> createState() => _RazorpayPaymentScreenState();
}

class _RazorpayPaymentScreenState extends State<RazorpayPaymentScreen> {
  static const _razorpayKey = String.fromEnvironment(
    'RAZORPAY_KEY_ID',
    defaultValue: 'rzp_test_1DP5mmOlF5G5ag',
  );

  Razorpay? _razorpay;
  bool _opening = false;
  final bool _isProcessing = false;
  String? _externalWallet;
  String? _selectedMethod;

  bool get _isCheckoutSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  void initState() {
    super.initState();
    if (_isCheckoutSupported) {
      _razorpay = Razorpay()
        ..on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess)
        ..on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentFailure)
        ..on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
    }
  }

  @override
  void dispose() {
    _razorpay?.clear();
    super.dispose();
  }

  void _openCheckout() {
    if (!_isCheckoutSupported) {
      _snack('Razorpay checkout is available on Android and iOS builds.',
          isError: true);
      return;
    }

    setState(() => _opening = true);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const ProcessingPaymentDialog(),
    );

    final amountInPaise = (widget.booking.totalPrice * 100).round();
    final options = {
      'key': _razorpayKey,
      'amount': amountInPaise,
      'currency': 'INR',
      'name': widget.booking.hotel.name,
      'description': 'Hotel booking ${widget.booking.bookingId}',
      'image': widget.booking.hotel.images.isNotEmpty
          ? widget.booking.hotel.images.first
          : null,
      'prefill': {
        'name': widget.booking.guestName,
        'email': widget.booking.guestEmail,
        'contact': widget.booking.guestPhone,
      },
      'notes': {
        'booking_id': widget.booking.bookingId,
        'hotel': widget.booking.hotel.name,
        'room_type': widget.booking.roomType.name,
        'guest_name': widget.booking.guestName,
        'check_in': widget.booking.checkIn.toIso8601String(),
        'check_out': widget.booking.checkOut.toIso8601String(),
        'payment_method': _selectedMethod ?? 'Razorpay Checkout',
      },
      'theme': {'color': '#8E24AA'},
      'retry': {'enabled': true, 'max_count': 1},
      'external': {
        'wallets': ['paytm'],
      },
    };

    _razorpay?.open(options);
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    final paymentId =
        response.paymentId ?? HotelPaymentService.generatePaymentId();
    final orderId = response.orderId ?? HotelPaymentService.generateOrderId();
    final paidBooking = HotelPaymentService.confirmPayment(
      booking: widget.booking,
      paymentMethod: _externalWallet == null
          ? 'Razorpay Checkout'
          : 'Razorpay Wallet - $_externalWallet',
      transactionId: HotelPaymentService.generateTransactionId(),
      paymentId: paymentId,
      orderId: orderId,
    );

    if (!mounted) return;
    Navigator.of(context, rootNavigator: true).pop(); // Close processing dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => PaymentSuccessDialog(
        bookingId: paidBooking.bookingId,
        onAutoClose: () {
          Navigator.of(context, rootNavigator: true).pop();
          Navigator.of(context).pushReplacement(
            _hotelFlowRoute(HotelBookingReceiptScreen(
              booking: paidBooking,
              bookingId: paidBooking.bookingId,
              bookingDate: DateTime.now(),
              paymentMethod: paidBooking.paymentMethod ?? 'Razorpay Checkout',
            )),
          );
        },
      ),
    );
  }

  void _handlePaymentFailure(PaymentFailureResponse response) {
    if (!mounted) return;
    setState(() => _opening = false);
    final message = response.message?.trim().isNotEmpty == true
        ? response.message!
        : 'Razorpay payment failed';
    _snack('Payment failed: $message', isError: true);
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    _externalWallet = response.walletName;
    if (!mounted) return;
    _snack('External wallet selected: ${response.walletName ?? 'Wallet'}');
  }

  void _snack(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? AppColors.error : AppColors.iconColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Razorpay Checkout'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _CheckoutCard(
              booking: widget.booking, selectedMethod: _selectedMethod),
          const SizedBox(height: 16),
          _MethodGrid(
            selectedMethod: _selectedMethod,
            onSelect: (m) => setState(() => _selectedMethod = m),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _opening ? null : _openCheckout,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.iconColor,
                foregroundColor: AppColors.textLight,
                disabledBackgroundColor: AppColors.border,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: _opening
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: AppColors.textLight,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      _selectedMethod == null
                          ? 'Open Razorpay Checkout'
                          : 'Pay Rs. ${widget.booking.totalPrice.toStringAsFixed(0)} via $_selectedMethod',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CheckoutCard extends StatelessWidget {
  final HotelBooking booking;
  final String? selectedMethod;

  const _CheckoutCard({required this.booking, this.selectedMethod});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF5B21B6), Color(0xFFB83280)],
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(
                  Icons.verified_user_outlined,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Official Razorpay Checkout',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'UPI, cards, net banking, wallets, EMI and pay later.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              if (selectedMethod != null)
                Padding(
                  padding: const EdgeInsets.only(left: 8.0),
                  child: Chip(
                    backgroundColor: AppColors.iconColor,
                    label: Text(
                      selectedMethod!,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ),
            ],
          ),
          const Divider(height: 28),
          _Row('Hotel', booking.hotel.name),
          _Row('Booking ID', booking.bookingId),
          _Row('Guest', booking.guestName),
          _Row('Mobile', booking.guestPhone),
          _Row('Amount', 'Rs. ${booking.totalPrice.toStringAsFixed(0)}'),
        ],
      ),
    );
  }
}

class _MethodGrid extends StatelessWidget {
  final String? selectedMethod;
  final ValueChanged<String?> onSelect;

  const _MethodGrid({this.selectedMethod, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    const methods = [
      _Method('UPI', 'GPay, PhonePe, Paytm, BHIM, QR', Icons.qr_code_2),
      _Method(
          'Cards', 'Debit, Credit, Visa, MasterCard, RuPay', Icons.credit_card),
      _Method('Net Banking', 'SBI, HDFC, ICICI, Axis and more',
          Icons.account_balance),
      _Method('Wallets', 'Paytm, Mobikwik, Freecharge',
          Icons.account_balance_wallet),
      _Method(
          'EMI', 'Credit card EMI and no cost EMI', Icons.payments_outlined),
      _Method('Pay Later', 'Simpl, LazyPay, OlaMoney Postpaid',
          Icons.schedule_outlined),
    ];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Enabled in Razorpay',
            style: TextStyle(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 12),
          ...methods.map((method) => _MethodTile(
                method: method,
                isSelected: selectedMethod == method.title,
                onTap: () => onSelect(method.title),
              )),
        ],
      ),
    );
  }
}

class _Method {
  final String title;
  final String subtitle;
  final IconData icon;

  const _Method(this.title, this.subtitle, this.icon);
}

class _MethodTile extends StatelessWidget {
  final _Method method;
  final bool isSelected;
  final VoidCallback onTap;

  const _MethodTile(
      {required this.method, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.iconColor.withAlpha((0.12 * 255).round())
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor:
                    isSelected ? AppColors.iconColor : AppColors.circleBg,
                foregroundColor:
                    isSelected ? Colors.white : AppColors.iconColor,
                child: Icon(method.icon, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      method.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: isSelected ? AppColors.iconColor : null,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      method.subtitle,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              if (isSelected)
                Icon(Icons.check_circle, color: AppColors.iconColor)
            ],
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;

  const _Row(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 92,
            child:
                Text(label, style: TextStyle(color: AppColors.textSecondary)),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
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
