import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/booking_store.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<Map<String, dynamic>> _upcomingBookings = [
    {
      'pnr': 'YO123456',
      'from': 'Mumbai',
      'to': 'Pune',
      'date': 'Today, 06:00 AM',
      'bus': 'Shivshahi AC',
      'seat': '5',
      'amount': '₹388',
      'status': 'Confirmed',
    },
    {
      'pnr': 'YO789012',
      'from': 'Pune',
      'to': 'Nashik',
      'date': 'Tomorrow, 09:00 AM',
      'bus': 'Asiad Express',
      'seat': '12',
      'amount': '₹250',
      'status': 'Confirmed',
    },
  ];

  final List<Map<String, dynamic>> _pastBookings = [
    {
      'pnr': 'YO345678',
      'from': 'Mumbai',
      'to': 'Aurangabad',
      'date': 'Yesterday, 07:00 AM',
      'bus': 'Shivneri Deluxe',
      'seat': '8',
      'amount': '₹450',
      'status': 'Completed',
    },
    {
      'pnr': 'YO901234',
      'from': 'Pune',
      'to': 'Mumbai',
      'date': '01 Apr, 10:00 AM',
      'bus': 'Hirakani Express',
      'seat': '15',
      'amount': '₹200',
      'status': 'Cancelled',
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.primaryColor,
        automaticallyImplyLeading: false,
        title: const Text(
          'My Bookings',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          tabs: const [Tab(text: 'Upcoming'), Tab(text: 'Past')],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          ValueListenableBuilder<List<Map<String, String>>>(
            valueListenable: BookingStore.bookings,
            builder: (context, dynamicBookings, _) {
              final merged = [
                ...dynamicBookings
                    .where((b) => (b['status'] ?? 'Confirmed') == 'Confirmed')
                    .map((b) => b.cast<String, dynamic>()),
                ..._upcomingBookings,
              ];
              return _buildBookingList(merged, isUpcoming: true);
            },
          ),
          ValueListenableBuilder<List<Map<String, String>>>(
            valueListenable: BookingStore.bookings,
            builder: (context, dynamicBookings, _) {
              final merged = [
                ...dynamicBookings
                    .where((b) => (b['status'] ?? '') != 'Confirmed')
                    .map((b) => b.cast<String, dynamic>()),
                ..._pastBookings,
              ];
              return _buildBookingList(merged, isUpcoming: false);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBookingList(
    List<Map<String, dynamic>> bookings, {
    required bool isUpcoming,
  }) {
    if (bookings.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.book_outlined, size: 80, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(
              isUpcoming ? 'No upcoming bookings' : 'No past bookings',
              style: TextStyle(color: Colors.grey.shade400, fontSize: 16),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        final booking = bookings[index];
        final isConfirmed = booking['status'] == 'Confirmed';
        final isCompleted = booking['status'] == 'Completed';

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withValues(alpha: 0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              // Status Bar
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color:
                      isConfirmed
                          ? AppTheme.successColor.withValues(alpha: 0.1)
                          : isCompleted
                          ? AppTheme.primaryColor.withValues(alpha: 0.1)
                          : AppTheme.errorColor.withValues(alpha: 0.1),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'PNR: ${booking['pnr']}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      booking['status'],
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color:
                            isConfirmed
                                ? AppTheme.successColor
                                : isCompleted
                                ? AppTheme.primaryColor
                                : AppTheme.errorColor,
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Route
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          booking['from'],
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward,
                          color: AppTheme.primaryColor,
                        ),
                        Text(
                          booking['to'],
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),
                    const Divider(),
                    const SizedBox(height: 12),

                    // Details
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildInfoItem(
                          Icons.calendar_today_outlined,
                          booking['date'],
                        ),
                        _buildInfoItem(
                          Icons.directions_bus_outlined,
                          booking['bus'],
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildInfoItem(
                          Icons.event_seat_outlined,
                          'Seat ${booking['seat']}',
                        ),
                        _buildInfoItem(Icons.currency_rupee, booking['amount']),
                      ],
                    ),

                    if (isUpcoming) ...[
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {},
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(
                                  color: AppTheme.errorColor,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: const Text(
                                'Cancel',
                                style: TextStyle(color: AppTheme.errorColor),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {},
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.primaryColor,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: const Text(
                                'View Ticket',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInfoItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppTheme.textSecondary),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
        ),
      ],
    );
  }
}
