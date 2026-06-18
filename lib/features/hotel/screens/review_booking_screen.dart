import 'package:cognexiai_safar/features/hotel/models/hotel_model.dart';
import 'package:cognexiai_safar/features/hotel/screens/razorpay_payment_screen.dart';
import 'package:cognexiai_safar/features/hotel/theme/hotel_app_theme.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ReviewBookingScreen extends StatelessWidget {
  final HotelBooking booking;

  const ReviewBookingScreen({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Review Booking'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _HeroCard(booking: booking),
                const SizedBox(height: 16),
                _ReviewCard(
                  title: 'Stay Details',
                  icon: Icons.calendar_month,
                  children: [
                    _InfoRow('Room Type', booking.roomType.name),
                    _InfoRow('Check-in', _date(booking.checkIn)),
                    _InfoRow('Check-out', _date(booking.checkOut)),
                    _InfoRow(
                      'Guests & Rooms',
                      '${booking.adults} Adult${booking.adults > 1 ? 's' : ''}${booking.children > 0 ? ', ${booking.children} Children' : ''} · ${booking.rooms} Room${booking.rooms > 1 ? 's' : ''}',
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _ReviewCard(
                  title: 'Guest Details',
                  icon: Icons.person_outline,
                  children: [
                    _InfoRow('Full Name', booking.guestName),
                    _InfoRow('Email', booking.guestEmail),
                    _InfoRow('Mobile Number', booking.guestPhone),
                    _InfoRow(
                      'Special Requests',
                      booking.specialRequests?.trim().isNotEmpty == true
                          ? booking.specialRequests!
                          : 'None',
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _ReviewCard(
                  title: 'Price Summary',
                  icon: Icons.receipt_long,
                  children: [
                    _InfoRow(
                      'Total Amount',
                      'Rs. ${booking.totalPrice.toStringAsFixed(0)}',
                      valueColor: AppColors.iconColor,
                      bold: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
          _BottomButton(
            label: 'Proceed To Payment',
            onPressed: () => Navigator.push(
              context,
              _hotelFlowRoute(RazorpayPaymentScreen(booking: booking)),
            ),
          ),
        ],
      ),
    );
  }

  static String _date(DateTime date) =>
      DateFormat('EEE, dd MMM yyyy').format(date);
}

class _HeroCard extends StatelessWidget {
  final HotelBooking booking;

  const _HeroCard({required this.booking});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: _cardDecoration(),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _HotelAdaptiveImage(
            image: booking.hotel.images.first,
            height: 170,
            width: double.infinity,
            fit: BoxFit.cover,
            fallback: Container(
              height: 170,
              color: AppColors.circleBg,
              child:
                  const Icon(Icons.hotel, size: 52, color: AppColors.iconColor),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  booking.hotel.name,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  booking.hotel.address,
                  style:
                      TextStyle(color: AppColors.textSecondary, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _ReviewCard({
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.circleBg,
                foregroundColor: AppColors.iconColor,
                child: Icon(icon, size: 20),
              ),
              const SizedBox(width: 10),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
            ],
          ),
          const Divider(height: 24),
          ...children,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final bool bold;

  const _InfoRow(this.label, this.value, {this.valueColor, this.bold = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 126,
            child:
                Text(label, style: TextStyle(color: AppColors.textSecondary)),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: valueColor ?? AppColors.textPrimary,
                fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const _BottomButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        14,
        20,
        MediaQuery.of(context).padding.bottom + 14,
      ),
      decoration: BoxDecoration(
        color: AppColors.card,
        boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 16)],
      ),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.iconColor,
            foregroundColor: AppColors.textLight,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          child:
              Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
        ),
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

class _HotelAdaptiveImage extends StatelessWidget {
  final String image;
  final double width;
  final double height;
  final BoxFit fit;
  final Widget fallback;

  const _HotelAdaptiveImage({
    required this.image,
    required this.width,
    required this.height,
    required this.fit,
    required this.fallback,
  });

  @override
  Widget build(BuildContext context) {
    if (image.startsWith('http')) {
      return Image.network(
        image,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => fallback,
      );
    }

    return Image.asset(
      image,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, __, ___) => fallback,
    );
  }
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
