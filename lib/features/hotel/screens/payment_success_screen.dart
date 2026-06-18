import 'package:cognexiai_safar/features/hotel/models/hotel_model.dart';
import 'package:cognexiai_safar/features/hotel/screens/hotel_transaction_history_screen.dart';
import 'package:cognexiai_safar/features/hotel/services/hotel_payment_service.dart';
import 'package:cognexiai_safar/features/hotel/theme/hotel_app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class PaymentSuccessScreen extends StatefulWidget {
  final HotelBooking booking;

  const PaymentSuccessScreen({super.key, required this.booking});

  @override
  State<PaymentSuccessScreen> createState() => _PaymentSuccessScreenState();
}

class _PaymentSuccessScreenState extends State<PaymentSuccessScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  bool _downloading = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _scale = CurvedAnimation(parent: _controller, curve: Curves.elasticOut);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _download() async {
    setState(() => _downloading = true);
    try {
      final savedAt = await HotelPaymentService.downloadReceipt(widget.booking);
      if (!mounted) return;
      _snack('Receipt downloaded: $savedAt');
    } catch (_) {
      if (!mounted) return;
      _snack('Unable to download receipt');
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  void _share() {
    Clipboard.setData(ClipboardData(
      text: HotelPaymentService.receiptText(widget.booking),
    ));
    _snack('Receipt details copied to clipboard');
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final booking = widget.booking;
    final paidAt = booking.paidAt ?? DateTime.now();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(22),
                children: [
                  const SizedBox(height: 24),
                  ScaleTransition(
                    scale: _scale,
                    child: Container(
                      width: 104,
                      height: 104,
                      margin: const EdgeInsets.only(bottom: 18),
                      decoration: BoxDecoration(
                        color: AppColors.success.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.success.withValues(alpha: 0.25),
                          width: 4,
                        ),
                      ),
                      child: const Icon(
                        Icons.check_circle,
                        color: AppColors.success,
                        size: 70,
                      ),
                    ),
                  ),
                  const Text(
                    'Booking Confirmed',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Your payment was successful.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: _cardDecoration(),
                    child: Column(
                      children: [
                        _Row('Hotel', booking.hotel.name),
                        _Row('Amount Paid',
                            'Rs. ${booking.totalPrice.toStringAsFixed(0)}'),
                        _Row('Payment Method',
                            booking.paymentMethod ?? 'Razorpay Checkout'),
                        _Row('Transaction ID', booking.transactionId ?? '-'),
                        _Row('Payment ID', booking.paymentId ?? '-'),
                        _Row('Order ID', booking.orderId ?? '-'),
                        _Row('Date & Time',
                            DateFormat('dd MMM yyyy, hh:mm a').format(paidAt)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                18,
                8,
                18,
                MediaQuery.of(context).padding.bottom + 16,
              ),
              child: Column(
                children: [
                  _ActionButton(
                    label: _downloading ? 'Downloading...' : 'Download Receipt',
                    icon: Icons.download_outlined,
                    onPressed: _downloading ? null : _download,
                  ),
                  const SizedBox(height: 10),
                  _ActionButton(
                    label: 'Share Receipt',
                    icon: Icons.share_outlined,
                    onPressed: _share,
                    outlined: true,
                  ),
                  const SizedBox(height: 10),
                  _ActionButton(
                    label: 'View Transaction History',
                    icon: Icons.history,
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const HotelTransactionHistoryScreen(),
                      ),
                    ),
                    outlined: true,
                  ),
                  const SizedBox(height: 10),
                  _ActionButton(
                    label: 'Back To Home',
                    icon: Icons.home_outlined,
                    onPressed: () =>
                        Navigator.popUntil(context, (r) => r.isFirst),
                    outlined: true,
                  ),
                ],
              ),
            ),
          ],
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
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 122,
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

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool outlined;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.outlined = false,
  });

  @override
  Widget build(BuildContext context) {
    final child = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 20),
        const SizedBox(width: 8),
        Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
      ],
    );

    if (outlined) {
      return SizedBox(
        width: double.infinity,
        child: OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.iconColor,
            side: const BorderSide(color: AppColors.iconColor),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          child: child,
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.iconColor,
          foregroundColor: AppColors.textLight,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        child: child,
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
