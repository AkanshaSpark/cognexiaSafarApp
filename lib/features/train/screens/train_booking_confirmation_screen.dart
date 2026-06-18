import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cognexiai_safar/features/train/models/train_booking_model.dart';

class TrainBookingConfirmationScreen extends StatefulWidget {
  const TrainBookingConfirmationScreen({super.key, required this.booking});
  final TrainBookingModel booking;

  @override
  State<TrainBookingConfirmationScreen> createState() =>
      _BookingConfirmationScreenState();
}

class _BookingConfirmationScreenState
    extends State<TrainBookingConfirmationScreen> {
  bool _showPDF = true; // Changed to true to show ticket by default

  void _viewTicket() {
    setState(() => _showPDF = true);
  }

  void _downloadPDF() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('PDF download started...')),
    );
  }

  void _shareTicket() {
    Share.share(
      'My Train Ticket: ${widget.booking.train.name} from ${widget.booking.query.fromStation} to ${widget.booking.query.toStation}. Booking Ref: ${_bookingReference()}',
      subject: 'Train Ticket - ${widget.booking.train.name}',
    );
  }

  String _bookingReference() {
    return 'TRN${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
  }

  @override
  Widget build(BuildContext context) {
    if (_showPDF) {
      return _buildPDFView();
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF2196F3),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).popUntil(
            (route) => route.isFirst,
          ),
        ),
        title: const Text(
          'Booking Confirmed!',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // ── Success Alert ──
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  border: Border.all(color: const Color(0xFF4CAF50)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: Color(0xFF4CAF50)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Payment Successful',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF2E7D32),
                            ),
                          ),
                          Text(
                            'Your train ticket has been booked successfully.',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF558B2F),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ── Booking Details Card ──
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFE0E0E0)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDetailRow(
                      'Booking Reference',
                      _bookingReference(),
                    ),
                    const SizedBox(height: 12),
                    _buildDetailRow(
                      'Train',
                      '${widget.booking.train.name} (${widget.booking.train.number})',
                    ),
                    const SizedBox(height: 12),
                    _buildDetailRow(
                      'Route',
                      '${widget.booking.query.fromStation} → ${widget.booking.query.toStation}',
                    ),
                    const SizedBox(height: 12),
                    _buildDetailRow(
                      'Date',
                      widget.booking.query.travelDate.toString(),
                    ),
                    const SizedBox(height: 12),
                    _buildDetailRow(
                      'Passengers',
                      '${widget.booking.travellers.length} Passenger(s)',
                    ),
                    const SizedBox(height: 12),
                    _buildDetailRow(
                      'Total Amount',
                      '₹${widget.booking.totalAmount.toStringAsFixed(0)}',
                      isBold: true,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // ── Action Buttons ──
              _buildActionButton(
                icon: Icons.visibility_outlined,
                label: 'View Ticket',
                onTap: _viewTicket,
              ),
              const SizedBox(height: 12),
              _buildActionButton(
                icon: Icons.download_outlined,
                label: 'Download PDF',
                onTap: _downloadPDF,
              ),
              const SizedBox(height: 12),
              _buildActionButton(
                icon: Icons.share_outlined,
                label: 'Share Ticket',
                onTap: _shareTicket,
              ),

              const SizedBox(height: 32),

              // ── Back Button ──
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).popUntil(
                    (route) => route.isFirst,
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2196F3),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Back to Home',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFF6B7A99),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
            color: const Color(0xFF1A2340),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFF2196F3)),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: const Color(0xFF2196F3), size: 20),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xFF2196F3),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPDFView() {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => setState(() => _showPDF = false),
        ),
        title: const Text(
          'Train Ticket',
          style: TextStyle(
            color: Color(0xFF1A2340),
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // ── Professional Black & White Ticket ──
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.black, width: 2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  // ── Header ──
                  Container(
                    color: Colors.black,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        const Text(
                          'TRAIN TICKET',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'BOOKING REFERENCE: ${_bookingReference()}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ── Divider ──
                  Container(
                    height: 2,
                    color: Colors.black,
                  ),

                  // ── Main Content ──
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        // ── Route ──
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.booking.query.fromStation,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'From',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF666666),
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              children: [
                                const Icon(Icons.arrow_forward,
                                    color: Colors.black),
                                const SizedBox(height: 4),
                                const Text(
                                  'Journey',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Color(0xFF666666),
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  widget.booking.query.toStation,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'To',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF666666),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // ── Divider ──
                        Container(
                          height: 1,
                          color: Colors.black26,
                        ),

                        const SizedBox(height: 20),

                        // ── Train Info ──
                        _buildTicketRow(
                          'Train Name',
                          widget.booking.train.name,
                        ),
                        _buildTicketRow(
                          'Train Number',
                          widget.booking.train.number,
                        ),
                        _buildTicketRow(
                          'Date',
                          widget.booking.query.travelDate.toString(),
                        ),
                        _buildTicketRow(
                          'Class',
                          widget.booking.query.travelClass,
                        ),

                        const SizedBox(height: 16),

                        // ── Divider ──
                        Container(
                          height: 1,
                          color: Colors.black26,
                        ),

                        const SizedBox(height: 16),

                        // ── Passenger Info ──
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'PASSENGERS',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ...List.generate(
                              widget.booking.travellers.length,
                              (i) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${i + 1}. ${widget.booking.travellers[i].name}',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    Text(
                                      'Age: ${widget.booking.travellers[i].age}',
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // ── Amount Box ──
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.black),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'TOTAL AMOUNT',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              Text(
                                '₹${widget.booking.totalAmount.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ── Footer ──
                  Container(
                    color: Colors.black87,
                    padding: const EdgeInsets.all(12),
                    child: const Text(
                      'This is a digital ticket. Please carry your mobile device or print this ticket during boarding.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── Download Button ──
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _downloadPDF,
                icon: const Icon(Icons.download),
                label: const Text('Download as PDF'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // ── Share Button ──
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _shareTicket,
                icon: const Icon(Icons.share),
                label: const Text('Share Ticket'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF8C42),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // ── View Booking Details Button ──
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => setState(() => _showPDF = false),
                icon: const Icon(Icons.info_outline),
                label: const Text('View Booking Details'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  side: const BorderSide(color: Colors.black),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTicketRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF666666),
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}