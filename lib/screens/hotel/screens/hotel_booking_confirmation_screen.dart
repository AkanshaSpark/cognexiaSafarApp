// ============================================================
//  hotel_booking_confirmation_screen.dart
//  Booking success + summary
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/hotel_model.dart';

class HotelBookingConfirmationScreen extends StatefulWidget {
  final HotelBooking booking;

  const HotelBookingConfirmationScreen({super.key, required this.booking});

  @override
  State<HotelBookingConfirmationScreen> createState() =>
      _HotelBookingConfirmationScreenState();
}

class _HotelBookingConfirmationScreenState
    extends State<HotelBookingConfirmationScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _scaleAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.elasticOut,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.4, 1.0),
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final booking = widget.booking;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  // Success Animation
                  const SizedBox(height: 24),
                  Center(
                    child: ScaleTransition(
                      scale: _scaleAnimation,
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.green.shade200, width: 3),
                        ),
                        child: Icon(
                          Icons.check_circle,
                          color: Colors.green.shade600,
                          size: 60,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  FadeTransition(
                    opacity: _fadeAnimation,
                    child: Column(
                      children: [
                        const Text(
                          'Booking Confirmed! 🎉',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1A1A2E),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Your hotel booking has been confirmed. Have a great stay!',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 14, height: 1.5),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Booking ID Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF006CE4).withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF006CE4).withValues(alpha: 0.2)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Booking ID',
                                style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                            Text(
                              booking.bookingId,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF006CE4),
                                letterSpacing: 1.2,
                              ),
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: () {
                            Clipboard.setData(ClipboardData(text: booking.bookingId));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Booking ID copied!')),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF006CE4),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.copy, color: Colors.white, size: 14),
                                SizedBox(width: 6),
                                Text('Copy', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Hotel Info
                  _ConfirmationCard(
                    title: 'Hotel Details',
                    icon: Icons.hotel,
                    children: [
                      _InfoRow(label: 'Hotel', value: booking.hotel.name),
                      _InfoRow(label: 'Room', value: booking.roomType.name),
                      _InfoRow(label: 'Address', value: booking.hotel.address),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Stay Details
                  _ConfirmationCard(
                    title: 'Stay Details',
                    icon: Icons.date_range,
                    children: [
                      _InfoRow(label: 'Check-in', value: _formatDate(booking.checkIn)),
                      _InfoRow(label: 'Check-out', value: _formatDate(booking.checkOut)),
                      _InfoRow(label: 'Duration', value: '${booking.nights} Night${booking.nights > 1 ? 's' : ''}'),
                      _InfoRow(
                        label: 'Guests',
                        value: '${booking.adults} Adults${booking.children > 0 ? ', ${booking.children} Children' : ''}',
                      ),
                      _InfoRow(label: 'Rooms', value: '${booking.rooms} Room${booking.rooms > 1 ? 's' : ''}'),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Guest Details
                  _ConfirmationCard(
                    title: 'Guest Details',
                    icon: Icons.person,
                    children: [
                      _InfoRow(label: 'Name', value: booking.guestName),
                      _InfoRow(label: 'Email', value: booking.guestEmail),
                      _InfoRow(label: 'Phone', value: booking.guestPhone),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Payment Info
                  _ConfirmationCard(
                    title: 'Payment Summary',
                    icon: Icons.receipt,
                    children: [
                      _InfoRow(
                        label: 'Total Paid',
                        value: '₹${booking.totalPrice.toStringAsFixed(0)}',
                        valueColor: const Color(0xFF006CE4),
                        valueBold: true,
                      ),
                      _InfoRow(
                        label: 'Status',
                        value: 'Confirmed',
                        valueColor: Colors.green.shade700,
                        valueBold: true,
                      ),
                    ],
                  ),

                  if (booking.specialRequests != null) ...[
                    const SizedBox(height: 12),
                    _ConfirmationCard(
                      title: 'Special Requests',
                      icon: Icons.note_alt,
                      children: [
                        Text(
                          booking.specialRequests!,
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 13, height: 1.5),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 20),

                  // Info Banner
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blue.shade100),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.blue.shade700, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Confirmation sent to ${booking.guestEmail}. Please carry a valid ID at check-in.',
                            style: TextStyle(fontSize: 12, color: Colors.blue.shade800, height: 1.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),

            // Bottom Actions
            Container(
              padding: EdgeInsets.only(
                left: 20, right: 20,
                top: 14,
                bottom: MediaQuery.of(context).padding.bottom + 14,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 12,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.download_outlined, size: 18),
                      label: const Text('Download Voucher', style: TextStyle(fontWeight: FontWeight.w700)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF006CE4),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.popUntil(context, (route) => route.isFirst);
                      },
                      icon: const Icon(Icons.home_outlined, size: 18),
                      label: const Text('Back to Home', style: TextStyle(fontWeight: FontWeight.w600)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF006CE4),
                        side: const BorderSide(color: Color(0xFF006CE4)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime d) {
    const months = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return '${days[d.weekday - 1]}, ${d.day} ${months[d.month]} ${d.year}';
  }
}

class _ConfirmationCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _ConfirmationCard({required this.title, required this.icon, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFF006CE4), size: 16),
              const SizedBox(width: 8),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            ],
          ),
          const Divider(height: 20),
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
  final bool valueBold;

  const _InfoRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.valueBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label,
                style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontWeight: valueBold ? FontWeight.w700 : FontWeight.w500,
                color: valueColor ?? const Color(0xFF1A1A2E),
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
