import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cognexiai_safar/features/holiday/theme/holiday_app_theme.dart';
import 'package:cognexiai_safar/features/holiday/utils/holiday_responsive_utils.dart';

class HolidayTicketScreen extends StatelessWidget {
  const HolidayTicketScreen({
    super.key,
    required this.ticketId,
    required this.passengerName,
    required this.mobile,
    required this.email,
    required this.gender,
    required this.pickupLocation,
    required this.billingLocation,
    required this.carTitle,
    required this.packageHours,
    required this.packageKms,
    required this.tripDate,
    required this.tripTime,
    required this.paymentMode,
    required this.amountPaid,
    required this.totalFare,
  });

  final String ticketId;
  final String passengerName;
  final String mobile;
  final String email;
  final String gender;
  final String pickupLocation;
  final String billingLocation;
  final String carTitle;
  final int packageHours;
  final int packageKms;
  final DateTime tripDate;
  final TimeOfDay tripTime;
  final String paymentMode;
  final int amountPaid;
  final int totalFare;

  @override
  Widget build(BuildContext context) {
    final responsive = HolidayResponsiveUtils.of(context);
    final dateText = DateFormat('EEE, d MMM yyyy').format(tripDate);
    final timeText = tripTime.format(context);

    return Scaffold(
      backgroundColor: HolidayAppTheme.pageBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF111111),
        elevation: 0.6,
        title: const Text(
          'Your Ticket',
          style: TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: responsive.contentMaxWidth),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                responsive.horizontalPadding,
                14,
                responsive.horizontalPadding,
                20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFDADADA)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.check_circle_rounded,
                              color: Color(0xFFC89200),
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Booking Confirmed',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF111111),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Ticket ID: $ticketId',
                          style: const TextStyle(
                            color: Color(0xFF8B6500),
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _detailCard(
                    title: 'Passenger Details',
                    children: [
                      _detailRow('Name', passengerName),
                      _detailRow('Mobile', '+91 $mobile'),
                      _detailRow('Email', email),
                      _detailRow('Gender', gender),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _detailCard(
                    title: 'Location Details',
                    children: [
                      _detailRow('Pickup', pickupLocation),
                      _detailRow('Billing', billingLocation),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _detailCard(
                    title: 'Booking Details',
                    children: [
                      _detailRow('Holiday', carTitle),
                      _detailRow(
                          'Package', '$packageHours Hrs / $packageKms Kms'),
                      _detailRow('Trip Date', dateText),
                      _detailRow('Trip Time', timeText),
                      _detailRow('Payment Mode', paymentMode),
                      _detailRow('Amount Paid', 'Rs. $amountPaid'),
                      _detailRow('Total Fare', 'Rs. $totalFare'),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () =>
                          Navigator.popUntil(context, (route) => route.isFirst),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'DONE',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _detailCard({
    required String title,
    required List<Widget> children,
  }) =>
      Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE1E1E1)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1A1A),
              ),
            ),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      );

  Widget _detailRow(String label, String value) => LayoutBuilder(
        builder: (context, constraints) {
          final labelWidth = constraints.maxWidth < 320
              ? 84.0
              : (constraints.maxWidth < 360 ? 94.0 : 108.0);
          return Padding(
            padding: const EdgeInsets.only(bottom: 7),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: labelWidth,
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: Color(0xFF6B6B6B),
                      fontSize: 12.8,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    value,
                    style: const TextStyle(
                      color: Color(0xFF101010),
                      fontSize: 13.2,
                      fontWeight: FontWeight.w600,
                      height: 1.25,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
}
