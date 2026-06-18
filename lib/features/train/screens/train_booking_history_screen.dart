import 'package:flutter/material.dart';
import 'package:cognexiai_safar/features/train/models/train_booking_model.dart';
import 'package:cognexiai_safar/features/train/services/train_booking_service.dart';
import 'package:cognexiai_safar/features/train/screens/train_ticket_screen.dart';

const _kOrange     = Color(0xFFFF8C42);
const _kOrangeSoft = Color(0xFFFFF1E8);
const _kPageBg     = Color(0xFFFFF6F0);
const _kCardBorder = Color(0xFFFFD9BF);
const _kTextDark   = Color(0xFF303030);

class TrainBookingHistoryScreen extends StatelessWidget {
  const TrainBookingHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bookings = TrainBookingService.instance.bookings;

    return Scaffold(
      backgroundColor: _kPageBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: _kTextDark, size: 22),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Booking History',
          style: TextStyle(
            color: _kTextDark,
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: bookings.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history_rounded,
                      size: 64, color: Color(0xFFFFD5B0)),
                  SizedBox(height: 16),
                  Text(
                    'No bookings yet',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: _kTextDark,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Your train bookings will appear here',
                    style: TextStyle(fontSize: 14, color: Color(0xFF9AA4B5)),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(14),
              itemCount: bookings.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) => _BookingCard(booking: bookings[i]),
            ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Booking Card
// ─────────────────────────────────────────────────────────────────────────────
class _BookingCard extends StatelessWidget {
  const _BookingCard({required this.booking});
  final TrainBookingModel booking;

  @override
  Widget build(BuildContext context) {
    final statusColor = booking.status == 'CONFIRMED'
        ? const Color(0xFF2E7D32)
        : const Color(0xFFE65100);
    final statusBg = booking.status == 'CONFIRMED'
        ? const Color(0xFFE8F5E9)
        : const Color(0xFFFFF3E0);

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => TrainTicketScreen(booking: booking)),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _kCardBorder, width: 1.2),
          boxShadow: const [
            BoxShadow(
                color: Color(0x0AFF8C42),
                blurRadius: 8,
                offset: Offset(0, 3))
          ],
        ),
        child: Column(
          children: [
            // ── Orange top bar ──
            Container(
              height: 5,
              decoration: const BoxDecoration(
                color: _kOrange,
                borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Train name + status ──
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${booking.train.number}  ${booking.train.name}',
                          style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: _kTextDark),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: statusBg,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          booking.status,
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: statusColor),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // ── From → To ──
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              booking.query.fromStation,
                              style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: _kTextDark),
                            ),
                            Text(
                              _fmtDate(booking.query.travelDate),
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF9AA4B5)),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward,
                          color: _kOrange, size: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              booking.query.toStation,
                              style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: _kTextDark),
                            ),
                            Text(
                              booking.selectedFare.classCode,
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF9AA4B5)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Divider(color: Color(0xFFEEEEEE), height: 1),
                  const SizedBox(height: 10),

                  // ── PNR + passengers + fare ──
                  Row(
                    children: [
                      // PNR
                      _InfoChip(
                          icon: Icons.confirmation_number_outlined,
                          label: 'PNR',
                          value: booking.pnr),
                      const SizedBox(width: 12),
                      // Passengers
                      _InfoChip(
                          icon: Icons.people_outline,
                          label: 'PAX',
                          value: '${booking.travellers.length}'),
                      const Spacer(),
                      // Total fare
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '₹${booking.totalAmount.toStringAsFixed(0)}',
                            style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: _kOrange),
                          ),
                          const Text('Total Fare',
                              style: TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF9AA4B5))),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // ── Passenger names ──
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: booking.travellers
                        .map((t) => Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: _kOrangeSoft,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                    color: _kCardBorder, width: 1),
                              ),
                              child: Text(
                                t.name,
                                style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: _kOrange),
                              ),
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: 10),

                  // ── View Ticket button ──
                  SizedBox(
                    width: double.infinity,
                    height: 40,
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                TrainTicketScreen(booking: booking)),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _kOrange,
                        side: const BorderSide(color: _kOrange, width: 1.2),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.receipt_long_outlined, size: 16),
                      label: const Text('View Ticket',
                          style: TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w600)),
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
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label, value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: const Color(0xFF9AA4B5)),
        const SizedBox(width: 4),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(
                    fontSize: 10, color: Color(0xFF9AA4B5))),
            Text(value,
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: _kTextDark)),
          ],
        ),
      ],
    );
  }
}

String _fmtDate(DateTime d) {
  const m = [
    'Jan','Feb','Mar','Apr','May','Jun',
    'Jul','Aug','Sep','Oct','Nov','Dec'
  ];
  const w = ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'];
  return '${d.day} ${m[d.month - 1]}, ${w[d.weekday - 1]}';
}