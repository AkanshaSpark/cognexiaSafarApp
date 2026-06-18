import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'receipt_pdf_generator.dart';
import '../theme/hotel_app_theme.dart';
import '../models/hotel_model.dart';

class HotelBookingReceiptScreen extends StatelessWidget {
  final HotelBooking booking;
  final String paymentMethod;
  final String bookingId;
  final DateTime bookingDate;

  const HotelBookingReceiptScreen({
    super.key,
    required this.booking,
    required this.paymentMethod,
    required this.bookingId,
    required this.bookingDate,
  });

  @override
  Widget build(BuildContext context) {
    // TODO: Implement premium UI as per requirements
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Booking Receipt'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // HEADER SECTION
              _HeaderSection(
                bookingId: bookingId,
                bookingDate: bookingDate,
              ),
              const SizedBox(height: 18),
              // HOTEL DETAILS
              _HotelDetailsSection(
                booking: booking,
                paymentMethod: paymentMethod,
              ),
              const SizedBox(height: 18),
              // GUEST DETAILS
              _GuestDetailsSection(booking: booking),
              const SizedBox(height: 18),
              // BOOKING SUMMARY
              _BookingSummarySection(booking: booking),
              const SizedBox(height: 28),
              // ACTION BUTTONS
              _ReceiptActions(
                booking: booking,
                bookingId: bookingId,
                bookingDate: bookingDate,
                paymentMethod: paymentMethod,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderSection extends StatelessWidget {
  final String bookingId;
  final DateTime bookingDate;
  const _HeaderSection({required this.bookingId, required this.bookingDate});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 10)],
      ),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.green[50],
              shape: BoxShape.circle,
            ),
            padding: const EdgeInsets.all(14),
            child:
                const Icon(Icons.check_circle, color: Colors.green, size: 44),
          ),
          const SizedBox(height: 12),
          const Text('Booking Confirmed',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.green)),
          const SizedBox(height: 6),
          Text('Booking ID: $bookingId',
              style: const TextStyle(fontSize: 15, color: Colors.black54)),
          const SizedBox(height: 2),
          Text(
            'Date: ',
            style: const TextStyle(fontSize: 14, color: Colors.black38),
          ),
          Text(
            '${bookingDate.day.toString().padLeft(2, '0')}-${bookingDate.month.toString().padLeft(2, '0')}-${bookingDate.year}  ${bookingDate.hour.toString().padLeft(2, '0')}:${bookingDate.minute.toString().padLeft(2, '0')}',
            style: const TextStyle(fontSize: 14, color: Colors.black38),
          ),
        ],
      ),
    );
  }
}

class _HotelDetailsSection extends StatelessWidget {
  final HotelBooking booking;
  final String paymentMethod;
  const _HotelDetailsSection(
      {required this.booking, required this.paymentMethod});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: booking.hotel.images.isNotEmpty
                ? Image.network(
                    booking.hotel.images.first,
                    height: 120,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  )
                : Container(
                    height: 120,
                    color: AppColors.circleBg,
                    child: const Icon(Icons.hotel,
                        size: 52, color: AppColors.iconColor),
                  ),
          ),
          const SizedBox(height: 12),
          Text(booking.hotel.name,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(booking.hotel.address,
              style: TextStyle(color: AppColors.textSecondary)),
          const Divider(height: 24),
          _InfoRow('Check-in', _date(booking.checkIn)),
          _InfoRow('Check-out', _date(booking.checkOut)),
          _InfoRow('Guests & Rooms',
              '${booking.adults} Adult${booking.adults > 1 ? 's' : ''}${booking.children > 0 ? ', ${booking.children} Children' : ''} · ${booking.rooms} Room${booking.rooms > 1 ? 's' : ''}'),
          _InfoRow('Room Type', booking.roomType.name),
          _InfoRow('Payment Method', paymentMethod),
          _InfoRow(
              'Amount Paid', 'Rs. ${booking.totalPrice.toStringAsFixed(0)}',
              valueColor: AppColors.iconColor, bold: true),
        ],
      ),
    );
  }

  String _date(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}-${date.month.toString().padLeft(2, '0')}-${date.year}';
}

class _GuestDetailsSection extends StatelessWidget {
  final HotelBooking booking;
  const _GuestDetailsSection({required this.booking});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Guest Details',
              style: TextStyle(fontWeight: FontWeight.w800)),
          const Divider(height: 24),
          _InfoRow('Full Name', booking.guestName),
          _InfoRow('Email', booking.guestEmail),
          _InfoRow('Mobile Number', booking.guestPhone),
        ],
      ),
    );
  }
}

class _BookingSummarySection extends StatelessWidget {
  final HotelBooking booking;
  const _BookingSummarySection({required this.booking});

  @override
  Widget build(BuildContext context) {
    // For demo, taxes = 12% of price
    final taxes = booking.totalPrice * 0.12;
    final roomPrice = booking.totalPrice - taxes;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Booking Summary',
              style: TextStyle(fontWeight: FontWeight.w800)),
          const Divider(height: 24),
          _InfoRow('Room Price', 'Rs. ${roomPrice.toStringAsFixed(0)}'),
          _InfoRow('Taxes & Fees', 'Rs. ${taxes.toStringAsFixed(0)}'),
          _InfoRow('Total Paid', 'Rs. ${booking.totalPrice.toStringAsFixed(0)}',
              valueColor: AppColors.iconColor, bold: true),
          _InfoRow('Payment Status', 'PAID',
              valueColor: Colors.green, bold: true),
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

class _ReceiptActions extends StatelessWidget {
  final HotelBooking booking;
  final String bookingId;
  final DateTime bookingDate;
  final String paymentMethod;
  const _ReceiptActions(
      {required this.booking,
      required this.bookingId,
      required this.bookingDate,
      required this.paymentMethod});

  Future<void> _downloadPdf(BuildContext context) async {
    // Generate PDF and save
    final pdf = await generateHotelReceiptPdf(
      booking: booking,
      bookingId: bookingId,
      bookingDate: bookingDate,
      paymentMethod: paymentMethod,
    );
    await Printing.layoutPdf(onLayout: (_) async => pdf, name: 'Hotel_Receipt_$bookingId.pdf');
  }

  Future<void> _shareReceipt(BuildContext context) async {
    final pdf = await generateHotelReceiptPdf(
      booking: booking,
      bookingId: bookingId,
      bookingDate: bookingDate,
      paymentMethod: paymentMethod,
    );
    await Share.shareXFiles([
      XFile.fromData(pdf,
          name: 'Hotel_Receipt_$bookingId.pdf', mimeType: 'application/pdf'),
    ], text: 'My hotel booking receipt');
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            ElevatedButton.icon(
              onPressed: () => _downloadPdf(context),
              icon: const Icon(Icons.download),
              label: const Text('Download Receipt'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.iconColor,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => _shareReceipt(context),
              icon: const Icon(Icons.share),
              label: const Text('Share Receipt'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple[100],
                foregroundColor: AppColors.iconColor,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              icon: const Icon(Icons.home),
              label: const Text('Back to Home'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.iconColor,
                side: BorderSide(color: AppColors.iconColor),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).pushNamed('/hotel/bookings');
              },
              icon: const Icon(Icons.list_alt),
              label: const Text('View My Bookings'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.deepPurple,
                side: const BorderSide(color: Colors.deepPurple),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
