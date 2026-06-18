import 'package:cognexiai_safar/core/services/booking_store.dart';
import 'package:cognexiai_safar/features/hotel/models/hotel_model.dart';
import 'package:cognexiai_safar/features/hotel/services/hotel_receipt_download_service.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class HotelPaymentService {
  HotelPaymentService._();

  static final ValueNotifier<List<HotelBooking>> transactions =
      ValueNotifier<List<HotelBooking>>([]);

  static String generateTransactionId() {
    final millis = DateTime.now().millisecondsSinceEpoch.toString();
    return 'TXN${millis.substring(millis.length - 10)}';
  }

  static String generatePaymentId() {
    final millis = DateTime.now().millisecondsSinceEpoch.toString();
    return 'pay_${millis.substring(millis.length - 10)}';
  }

  static String generateOrderId() {
    final millis = DateTime.now().millisecondsSinceEpoch.toString();
    return 'order_${millis.substring(millis.length - 10)}';
  }

  static HotelBooking confirmPayment({
    required HotelBooking booking,
    required String paymentMethod,
    String? transactionId,
    String? paymentId,
    String? orderId,
  }) {
    final paidBooking = booking.copyWith(
      status: BookingStatus.confirmed,
      paymentMethod: paymentMethod,
      transactionId: transactionId ?? generateTransactionId(),
      paymentId: paymentId,
      orderId: orderId,
      paidAt: DateTime.now(),
    );

    final current = List<HotelBooking>.from(transactions.value);
    current.insert(0, paidBooking);
    transactions.value = current;

    BookingStore.addBooking({
      'title': paidBooking.hotel.name,
      'subtitle': paidBooking.roomType.name,
      'date': DateFormat('dd MMM yyyy').format(paidBooking.checkIn),
      'amount': 'Rs. ${paidBooking.totalPrice.toStringAsFixed(0)}',
      'status': 'Paid',
      'type': 'Hotel',
    });

    return paidBooking;
  }

  static String receiptText(HotelBooking booking) {
    final paidAt = booking.paidAt ?? DateTime.now();
    return [
      'Cognexia Safar Hotel Receipt',
      'Hotel: ${booking.hotel.name}',
      'Guest: ${booking.guestName}',
      'Email: ${booking.guestEmail}',
      'Mobile: ${booking.guestPhone}',
      'Room: ${booking.roomType.name}',
      'Check-in: ${_formatDate(booking.checkIn)}',
      'Check-out: ${_formatDate(booking.checkOut)}',
      'Payment: ${booking.paymentMethod ?? 'Paid'}',
      'Transaction ID: ${booking.transactionId ?? '-'}',
      'Payment ID: ${booking.paymentId ?? '-'}',
      'Order ID: ${booking.orderId ?? '-'}',
      'Amount: Rs. ${booking.totalPrice.toStringAsFixed(0)}',
      'GST/Taxes: Included',
      'Booking Date: ${_formatDateTime(paidAt)}',
      'Status: Paid',
    ].join('\n');
  }

  static Future<String> downloadReceipt(HotelBooking booking) async {
    final fileName =
        'hotel_receipt_${booking.transactionId ?? booking.bookingId}.pdf';
    final pdfBytes = await buildReceiptPdfBytes(booking);
    return downloadReceiptPdf(fileName: fileName, pdfBytes: pdfBytes);
  }

  static Future<Uint8List> buildReceiptPdfBytes(HotelBooking booking) async {
    final subtotal = booking.totalPrice / 1.12;
    final taxes = booking.totalPrice - subtotal;
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => [
          pw.Text(
            'Cognexia Safar - Hotel Receipt',
            style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          pw.Text('Status: Paid', style: const pw.TextStyle(fontSize: 12)),
          pw.SizedBox(height: 18),
          _section('Hotel Details', [
            _row('Hotel', booking.hotel.name),
            _row('Address', booking.hotel.address),
            _row('Room Type', booking.roomType.name),
            _row('Check-in', _formatDate(booking.checkIn)),
            _row('Check-out', _formatDate(booking.checkOut)),
            _row('Guests',
                '${booking.adults} adult(s), ${booking.children} child(ren)'),
            _row('Rooms', '${booking.rooms}'),
          ]),
          _section('Guest Details', [
            _row('Guest Name', booking.guestName),
            _row('Email', booking.guestEmail),
            _row('Mobile', booking.guestPhone),
            if (booking.specialRequests?.trim().isNotEmpty ?? false)
              _row('Special Requests', booking.specialRequests!.trim()),
          ]),
          _section('Payment Details', [
            _row('Payment Method', booking.paymentMethod ?? 'Paid'),
            _row('Transaction ID', booking.transactionId ?? '-'),
            _row('Payment ID', booking.paymentId ?? '-'),
            _row('Order ID', booking.orderId ?? '-'),
            _row('Booking Date',
                _formatDateTime(booking.paidAt ?? booking.bookedAt)),
            _row('Subtotal', 'INR ${subtotal.toStringAsFixed(0)}'),
            _row('GST/Taxes', 'INR ${taxes.toStringAsFixed(0)}'),
            _row('Amount Paid', 'INR ${booking.totalPrice.toStringAsFixed(0)}'),
            _row('Status', 'Paid'),
          ]),
          pw.SizedBox(height: 18),
          pw.Text(
            'Thank you for booking with Cognexia Safar.',
            style: const pw.TextStyle(fontSize: 12),
          ),
        ],
      ),
    );

    return pdf.save();
  }

  static pw.Widget _section(String title, List<MapEntry<String, String>> rows) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 12),
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey400),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(title, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 8),
          ...rows.map(
            (row) => pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 5),
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.SizedBox(
                    width: 110,
                    child: pw.Text(
                      row.key,
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                    ),
                  ),
                  pw.Expanded(child: pw.Text(': ${row.value}')),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static MapEntry<String, String> _row(String label, String value) {
    return MapEntry(label, value);
  }

  static String _formatDate(DateTime date) {
    return DateFormat('EEE, dd MMM yyyy').format(date);
  }

  static String _formatDateTime(DateTime date) {
    return DateFormat('dd MMM yyyy, hh:mm a').format(date);
  }
}
