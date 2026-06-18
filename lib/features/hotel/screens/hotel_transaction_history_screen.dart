import 'package:cognexiai_safar/features/hotel/models/hotel_model.dart';
import 'package:cognexiai_safar/features/hotel/screens/payment_success_screen.dart';
import 'package:cognexiai_safar/features/hotel/services/hotel_payment_service.dart';
import 'package:cognexiai_safar/features/hotel/theme/hotel_app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class HotelTransactionHistoryScreen extends StatelessWidget {
  const HotelTransactionHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Transaction History'),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          bottom: const TabBar(
            indicatorColor: Color(0xFF9E3FB2),
            labelColor: Colors.black,
            unselectedLabelColor: Colors.black54,
            tabs: [
              Tab(text: 'Upcoming Bookings'),
              Tab(text: 'Past Bookings'),
            ],
          ),
        ),
        body: ValueListenableBuilder<List<HotelBooking>>(
          valueListenable: HotelPaymentService.transactions,
          builder: (context, bookings, _) {
            final now = DateTime.now();
            final upcoming =
                bookings.where((b) => !b.checkOut.isBefore(now)).toList();
            final past =
                bookings.where((b) => b.checkOut.isBefore(now)).toList();

            return TabBarView(
              children: [
                _BookingList(bookings: upcoming),
                _BookingList(bookings: past),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BookingList extends StatelessWidget {
  final List<HotelBooking> bookings;

  const _BookingList({required this.bookings});

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return Center(
        child: Text(
          'No bookings found',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: bookings.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) => _BookingCard(booking: bookings[index]),
    );
  }
}

class _BookingCard extends StatelessWidget {
  final HotelBooking booking;

  const _BookingCard({required this.booking});

  Future<void> _download(BuildContext context) async {
    try {
      final savedAt = await HotelPaymentService.downloadReceipt(booking);
      if (context.mounted) _snack(context, 'Receipt downloaded: $savedAt');
    } catch (_) {
      if (context.mounted) _snack(context, 'Unable to download receipt');
    }
  }

  void _share(BuildContext context) {
    Clipboard.setData(
        ClipboardData(text: HotelPaymentService.receiptText(booking)));
    _snack(context, 'Receipt details copied to clipboard');
  }

  void _snack(BuildContext context, String message) {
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
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.network(
                  booking.hotel.images.first,
                  width: 82,
                  height: 82,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 82,
                    height: 82,
                    color: AppColors.circleBg,
                    child: const Icon(Icons.hotel, color: AppColors.iconColor),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.hotel.name,
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Rs. ${booking.totalPrice.toStringAsFixed(0)} · ${booking.paymentMethod ?? 'Paid'}',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      DateFormat('dd MMM yyyy').format(booking.checkIn),
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.success.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Paid',
                        style: TextStyle(
                          color: AppColors.success,
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _ChipButton(
                label: 'Download Receipt',
                icon: Icons.download_outlined,
                onTap: () => _download(context),
              ),
              _ChipButton(
                label: 'Share Receipt',
                icon: Icons.share_outlined,
                onTap: () => _share(context),
              ),
              _ChipButton(
                label: 'View Details',
                icon: Icons.visibility_outlined,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PaymentSuccessScreen(booking: booking),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChipButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _ChipButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(icon, size: 18, color: AppColors.iconColor),
      label: Text(label),
      onPressed: onTap,
      labelStyle: const TextStyle(
        color: AppColors.iconColor,
        fontWeight: FontWeight.w700,
      ),
      backgroundColor: AppColors.circleBg,
      side: BorderSide(color: AppColors.iconColor.withValues(alpha: 0.18)),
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
