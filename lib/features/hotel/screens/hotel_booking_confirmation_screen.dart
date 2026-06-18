// ============================================================
//  hotel_booking_confirmation_screen.dart
//  Booking success + summary
// ============================================================

import 'package:cognexiai_safar/features/hotel/models/hotel_model.dart';
import 'package:cognexiai_safar/features/hotel/services/hotel_receipt_download_service.dart';
import 'package:cognexiai_safar/features/hotel/theme/hotel_app_theme.dart';
import 'package:cognexiai_safar/features/hotel/widgets/hotel_circle_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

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
  bool _isDownloadingReceipt = false;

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
      backgroundColor: AppColors.background,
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
                          color: AppColors.success.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.success.withValues(alpha: 0.25),
                            width: 3,
                          ),
                        ),
                        child: const Center(
                          child: HotelCircleIcon(
                            icon: Icons.check_circle,
                            size: 70,
                            iconSize: 36,
                          ),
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
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Your hotel booking has been confirmed. Have a great stay!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 14,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Booking ID Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.circleBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.circleBg,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Booking ID',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            Text(
                              booking.bookingId,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppColors.iconColor,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: () {
                            Clipboard.setData(
                              ClipboardData(text: booking.bookingId),
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Booking ID copied!'),
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.iconColor,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Row(
                              children: [
                                HotelCircleIcon(
                                  icon: Icons.copy,
                                  size: 24,
                                  iconSize: 12,
                                  padding: EdgeInsets.all(5),
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'Copy',
                                  style: TextStyle(
                                    color: AppColors.textLight,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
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
                      _InfoRow(
                        label: 'Check-in',
                        value: _formatDate(booking.checkIn),
                      ),
                      _InfoRow(
                        label: 'Check-out',
                        value: _formatDate(booking.checkOut),
                      ),
                      _InfoRow(
                        label: 'Duration',
                        value:
                            '${booking.nights} Night${booking.nights > 1 ? 's' : ''}',
                      ),
                      _InfoRow(
                        label: 'Guests',
                        value:
                            '${booking.adults} Adults${booking.children > 0 ? ', ${booking.children} Children' : ''}',
                      ),
                      _InfoRow(
                        label: 'Rooms',
                        value:
                            '${booking.rooms} Room${booking.rooms > 1 ? 's' : ''}',
                      ),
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
                        valueColor: AppColors.iconColor,
                        valueBold: true,
                      ),
                      _InfoRow(
                        label: 'Status',
                        value: 'Confirmed',
                        valueColor: AppColors.success,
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
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 20),

                  // Info Banner
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.circleBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.circleBg,
                      ),
                    ),
                    child: Row(
                      children: [
                        const HotelCircleIcon(icon: Icons.info_outline),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Confirmation sent to ${booking.guestEmail}. Please carry a valid ID at check-in.',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.iconColor,
                              height: 1.5,
                            ),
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
                left: 20,
                right: 20,
                top: 14,
                bottom: MediaQuery.of(context).padding.bottom + 14,
              ),
              decoration: BoxDecoration(
                color: AppColors.card,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.shadow,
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
                      onPressed:
                          _isDownloadingReceipt ? null : _downloadReceipt,
                      icon: _isDownloadingReceipt
                          ? const SizedBox(
                              height: 16,
                              width: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.textLight,
                              ),
                            )
                          : const HotelCircleIcon(
                              icon: Icons.receipt_long_outlined,
                              size: 28,
                              iconSize: 14,
                              padding: EdgeInsets.all(6),
                            ),
                      label: Text(
                        _isDownloadingReceipt
                            ? 'Downloading Receipt...'
                            : 'Download Receipt',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.iconColor,
                        foregroundColor: AppColors.textLight,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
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
                      icon: const HotelCircleIcon(
                        icon: Icons.home_outlined,
                        size: 28,
                        iconSize: 14,
                        padding: EdgeInsets.all(6),
                      ),
                      label: const Text(
                        'Back to Home',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.iconColor,
                        side: const BorderSide(color: AppColors.iconColor),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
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
    const months = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return '${days[d.weekday - 1]}, ${d.day} ${months[d.month]} ${d.year}';
  }

  String _formatDateTime(DateTime d) {
    final date = _formatDate(d);
    final hour = d.hour.toString().padLeft(2, '0');
    final minute = d.minute.toString().padLeft(2, '0');
    return '$date $hour:$minute';
  }

  Future<Uint8List> _buildReceiptPdfBytes(HotelBooking booking) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (context) => [
          pw.Text(
            'Cognexia Safar - Hotel Booking Receipt',
            style: pw.TextStyle(
              fontSize: 20,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 16),
          _pdfSection(
            title: 'Booking',
            rows: [
              _pdfRow('Booking ID', booking.bookingId),
              _pdfRow('Booked On', _formatDateTime(booking.bookedAt)),
              _pdfRow('Status', 'Confirmed'),
            ],
          ),
          _pdfSection(
            title: 'Hotel Stay',
            rows: [
              _pdfRow('Hotel Name', booking.hotel.name),
              _pdfRow('Room Type', booking.roomType.name),
              _pdfRow('Address', booking.hotel.address),
              _pdfRow('Check-in', _formatDate(booking.checkIn)),
              _pdfRow('Check-out', _formatDate(booking.checkOut)),
              _pdfRow(
                'Guests',
                '${booking.adults} adult(s), ${booking.children} child(ren)',
              ),
              _pdfRow('Rooms', '${booking.rooms}'),
              _pdfRow('Duration', '${booking.nights} night(s)'),
            ],
          ),
          _pdfSection(
            title: 'Guest & Payment',
            rows: [
              _pdfRow('Guest Name', booking.guestName),
              _pdfRow('Guest Email', booking.guestEmail),
              _pdfRow('Guest Phone', booking.guestPhone),
              _pdfRow(
                'Total Price',
                'INR ${booking.totalPrice.toStringAsFixed(0)}',
              ),
            ],
          ),
          if (booking.specialRequests != null &&
              booking.specialRequests!.trim().isNotEmpty)
            _pdfSection(
              title: 'Special Requests',
              rows: [_pdfRow('Notes', booking.specialRequests!.trim())],
            ),
          pw.SizedBox(height: 20),
          pw.Text(
            'Thank you for booking with Cognexia Safar.',
            style: const pw.TextStyle(fontSize: 12),
          ),
        ],
      ),
    );

    return pdf.save();
  }

  Future<void> _downloadReceipt() async {
    final booking = widget.booking;
    debugPrint(
      '[Receipt] Download button clicked for booking ID: ${booking.bookingId}',
    );
    setState(() => _isDownloadingReceipt = true);

    try {
      final fileName = 'receipt_${booking.bookingId}.pdf';
      debugPrint('[Receipt] Generating PDF: $fileName');
      final pdfBytes = await _buildReceiptPdfBytes(booking);

      debugPrint('[Receipt] PDF generated (${pdfBytes.lengthInBytes} bytes)');
      final savedAt = await downloadReceiptPdf(
        fileName: fileName,
        pdfBytes: pdfBytes,
      );
      debugPrint('[Receipt] Receipt saved/downloaded at: $savedAt');

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Receipt downloaded successfully: $savedAt'),
          duration: const Duration(seconds: 3),
        ),
      );
    } catch (error, stackTrace) {
      debugPrint('[Receipt] Download failed: $error');
      debugPrint('$stackTrace');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to download receipt. Please try again.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isDownloadingReceipt = false);
      }
    }
  }

  pw.Widget _pdfSection({
    required String title,
    required List<MapEntry<String, String>> rows,
  }) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 12),
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey400),
        borderRadius: pw.BorderRadius.circular(6),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            title,
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 13),
          ),
          pw.SizedBox(height: 8),
          ...rows.map(
            (row) => pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 4),
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.SizedBox(
                    width: 90,
                    child: pw.Text(
                      row.key,
                      style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  pw.Expanded(
                    child: pw.Text(
                      ': ${row.value}',
                      style: const pw.TextStyle(fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  MapEntry<String, String> _pdfRow(String label, String value) {
    return MapEntry(label, value);
  }
}

class _ConfirmationCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _ConfirmationCard({
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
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
              HotelCircleIcon(icon: icon, size: 30, iconSize: 15),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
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
            child: Text(
              label,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontWeight: valueBold ? FontWeight.w700 : FontWeight.w500,
                color: valueColor ?? AppColors.textPrimary,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
