import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'flight_itinerary_screen.dart';

class FlightMyBookingsScreen extends StatelessWidget {
  const FlightMyBookingsScreen({super.key});

  static const List<Map<String, dynamic>> _dummyBookings = [
    {
      'from': 'Delhi',
      'to': 'Mumbai',
      'date': '24 Apr 2026',
      'departTime': '08:30',
      'arriveTime': '10:45',
      'duration': '2h 15m',
      'airline': 'IndiGo',
      'flightCode': '6E 412',
      'status': 'CONFIRMED',
      'pnr': 'PNR762814',
      'amount': 'INR 8,750',
      'stops': 'Non-stop',
      'passengers': [
        {'name': 'Anoop Jain', 'type': 'Adult'},
        {'name': 'Neha Sharma', 'type': 'Adult'},
      ],
      'addons': {
        'seat': '12A',
        'meal': 'Veg Meal',
        'baggage': '20 kg',
      },
    },
    {
      'from': 'Bengaluru',
      'to': 'Kolkata',
      'date': '12 Mar 2026',
      'departTime': '17:10',
      'arriveTime': '19:55',
      'duration': '2h 45m',
      'airline': 'Air India',
      'flightCode': 'AI 773',
      'status': 'CONFIRMED',
      'pnr': 'PNR918553',
      'amount': 'INR 7,980',
      'stops': '1 Stop',
      'passengers': [
        {'name': 'Rohan Mehta', 'type': 'Adult'},
      ],
      'addons': {
        'seat': '14C',
        'meal': 'No Meal',
        'baggage': '15 kg',
      },
    },
    {
      'from': 'Jaipur',
      'to': 'Hyderabad',
      'date': '05 Jan 2026',
      'departTime': '06:05',
      'arriveTime': '08:25',
      'duration': '2h 20m',
      'airline': 'Akasa Air',
      'flightCode': 'QP 218',
      'status': 'CONFIRMED',
      'pnr': 'PNR330761',
      'amount': 'INR 6,540',
      'stops': 'Non-stop',
      'passengers': [
        {'name': 'Priya Nair', 'type': 'Adult'},
      ],
      'addons': {
        'seat': '10F',
        'meal': 'Non-Veg Meal',
        'baggage': '25 kg',
      },
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F7FC),
      appBar: AppBar(
        title: const Text('My Bookings'),
        backgroundColor: FlightBrandColors.primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _dummyBookings.isEmpty
          ? _buildEmptyState()
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
              itemCount: _dummyBookings.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final booking = _dummyBookings[index];
                return _bookingCard(context, booking);
              },
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                color: const Color(0xFFEAF2FF),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(
                Icons.luggage_rounded,
                color: FlightBrandColors.primaryBlue,
                size: 32,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'No bookings yet',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Your upcoming and past flight bookings will appear here.',
              style: TextStyle(
                color: Colors.blueGrey.shade600,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _bookingCard(BuildContext context, Map<String, dynamic> booking) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => FlightItineraryScreen(
              journeyDetails: '${booking['from']} -> ${booking['to']}',
              totalAmount: booking['amount'] as String,
              airline: booking['airline'] as String,
              flightCode: booking['flightCode'] as String,
              from: booking['from'] as String,
              to: booking['to'] as String,
              departTime: booking['departTime'] as String,
              arriveTime: booking['arriveTime'] as String,
              duration: booking['duration'] as String,
              date: booking['date'] as String,
              stops: booking['stops'] as String,
              passengers: List<Map<String, String>>.from(
                booking['passengers'] as List,
              ),
              selectedAddons: Map<String, String>.from(
                booking['addons'] as Map,
              ),
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${booking['from']} -> ${booking['to']}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: Text(
                    booking['status'] as String,
                    style: TextStyle(
                      color: Colors.green.shade700,
                      fontWeight: FontWeight.w800,
                      fontSize: 10.5,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.calendar_today_rounded, size: 14, color: Colors.blueGrey.shade600),
                const SizedBox(width: 6),
                Text(
                  '${booking['date']}  â€¢  ${booking['departTime']} - ${booking['arriveTime']}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.blueGrey.shade600,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.flight_takeoff_rounded, size: 14, color: Colors.blueGrey.shade600),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${booking['airline']}  â€¢  ${booking['flightCode']}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Divider(color: Colors.grey.shade200),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'PNR: ${booking['pnr']}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.blueGrey.shade700,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  booking['amount'] as String,
                  style: const TextStyle(
                    fontSize: 15,
                    color: FlightBrandColors.primaryBlue,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
