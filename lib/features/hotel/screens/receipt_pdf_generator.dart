import 'dart:typed_data';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import '../models/hotel_model.dart';

Future<Uint8List> generateHotelReceiptPdf({
  required HotelBooking booking,
  required String bookingId,
  required DateTime bookingDate,
  required String paymentMethod,
}) async {
  final pdf = pw.Document();
  pdf.addPage(
    pw.Page(
      build: (context) {
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('Hotel Booking Receipt', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 12),
            pw.Text('Booking ID: $bookingId'),
            pw.Text('Booking Date: ${bookingDate.toString()}'),
            pw.SizedBox(height: 16),
            pw.Text('Hotel: ${booking.hotel.name}'),
            pw.Text('Location: ${booking.hotel.address}'),
            pw.Text('Check-in: ${booking.checkIn}'),
            pw.Text('Check-out: ${booking.checkOut}'),
            pw.Text('Guests: ${booking.adults} Adults, ${booking.children} Children'),
            pw.Text('Rooms: ${booking.rooms}'),
            pw.Text('Room Type: ${booking.roomType.name}'),
            pw.Text('Payment Method: $paymentMethod'),
            pw.Text('Amount Paid: Rs. ${booking.totalPrice.toStringAsFixed(0)}'),
            pw.SizedBox(height: 16),
            pw.Text('Guest Name: ${booking.guestName}'),
            pw.Text('Email: ${booking.guestEmail}'),
            pw.Text('Mobile: ${booking.guestPhone}'),
            pw.SizedBox(height: 16),
            pw.Text('Payment Status: PAID', style: pw.TextStyle(color: PdfColors.green, fontWeight: pw.FontWeight.bold)),
          ],
        );
      },
    ),
  );
  return pdf.save();
}
