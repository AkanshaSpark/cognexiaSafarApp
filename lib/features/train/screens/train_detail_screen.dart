import 'dart:io';

// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import 'package:cognexiai_safar/features/train/models/train_booking_model.dart';
import 'package:cognexiai_safar/features/train/screens/train_booking_history_screen.dart';
import 'package:cognexiai_safar/features/train/services/train_pdf_ticket_service.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  TRAIN TICKET SCREEN
// ─────────────────────────────────────────────────────────────────────────────

class TrainTicketScreen extends StatefulWidget {
  const TrainTicketScreen({super.key, required this.booking});
  final TrainBookingModel booking;

  @override
  State<TrainTicketScreen> createState() => _TrainTicketScreenState();
}

class _TrainTicketScreenState extends State<TrainTicketScreen>
    with SingleTickerProviderStateMixin {
  bool _isGeneratingPdf = false;
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  TrainBookingModel get b => widget.booking;
  bool get _isConfirmed => b.status == 'CONFIRMED';

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut));
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  // ── PDF helpers ──────────────────────────────────────────────────────────────

  Future<Uint8List> _generatePdfBytes() async {
    final doc = await TrainPdfTicketService.buildDocument(b);
    return doc.save();
  }

  /// Web: open PDF in a new browser tab.
  void _webOpenInTab(Uint8List bytes) {
    final blob = html.Blob([bytes], 'application/pdf');
    final url = html.Url.createObjectUrlFromBlob(blob);
    html.window.open(url, '_blank');
    html.Url.revokeObjectUrl(url);
  }

  /// Web: trigger browser file download.
  void _webDownload(Uint8List bytes) {
    final blob = html.Blob([bytes], 'application/pdf');
    final url = html.Url.createObjectUrlFromBlob(blob);
    html.AnchorElement(href: url)
      ..setAttribute('download', 'Ticket_${b.pnr}.pdf')
      ..click();
    html.Url.revokeObjectUrl(url);
  }

  /// Native: save PDF bytes to temp directory.
  Future<String> _savePdfToTemp(Uint8List bytes) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/Ticket_${b.pnr}.pdf');
    await file.writeAsBytes(bytes);
    return file.path;
  }

  // ── Actions ──────────────────────────────────────────────────────────────────

  Future<void> _viewTicket() async {
    setState(() => _isGeneratingPdf = true);
    try {
      final bytes = await _generatePdfBytes();
      if (!mounted) return;
      if (kIsWeb) {
        _webOpenInTab(bytes);
      } else {
        final path = await _savePdfToTemp(bytes);
        if (mounted) _showSnack('Ticket saved to: $path');
      }
    } catch (e) {
      if (mounted) _showSnack('Could not open ticket: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isGeneratingPdf = false);
    }
  }

  Future<void> _downloadTicket() async {
    setState(() => _isGeneratingPdf = true);
    try {
      final bytes = await _generatePdfBytes();
      if (!mounted) return;
      if (kIsWeb) {
        _webDownload(bytes);
        if (mounted) _showSnack('Ticket downloaded!');
      } else {
        final path = await _savePdfToTemp(bytes);
        if (mounted) _showSnack('Ticket saved to: $path');
      }
    } catch (e) {
      if (mounted) _showSnack('Download failed: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isGeneratingPdf = false);
    }
  }

  Future<void> _shareTicket() async {
    setState(() => _isGeneratingPdf = true);
    try {
      final bytes = await _generatePdfBytes();
      if (!mounted) return;
      if (kIsWeb) {
        // Web Share API — works on mobile browsers; falls back to download on desktop
        final shareData = {
          'title': 'Train Ticket – PNR ${b.pnr}',
          'text': 'Here is your train ticket for ${b.train.name}.',
        };
        final navigator = html.window.navigator;
        try {
          await navigator.share(shareData);
        } catch (_) {
          _webDownload(bytes);
          if (mounted) {
            _showSnack('Ticket downloaded (share not supported here)');
          }
        }
      } else {
        final path = await _savePdfToTemp(bytes);
        if (mounted) _showSnack('Ticket saved to: $path');
      }
    } catch (e) {
      if (mounted) _showSnack('Share failed: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isGeneratingPdf = false);
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor:
            isError ? const Color(0xFFB00020) : const Color(0xFF1A2340),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // ── BUILD ────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: SlideTransition(
            position: _slideAnim,
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  pinned: true,
                  expandedHeight: 130,
                  backgroundColor: const Color(0xFF1A2340),
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded,
                        color: Colors.white, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                  flexibleSpace: FlexibleSpaceBar(
                    background: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF1A2340), Color(0xFF2C3E6B)],
                        ),
                      ),
                      padding: const EdgeInsets.fromLTRB(20, 56, 20, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            _isConfirmed
                                ? 'Booking Confirmed!'
                                : 'Waitlist Booking',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(b.train.name,
                              style: const TextStyle(
                                  color: Colors.white60, fontSize: 13)),
                        ],
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _StatusBanner(isConfirmed: _isConfirmed),
                      const SizedBox(height: 16),
                      _TicketCard(booking: b),
                      const SizedBox(height: 16),
                      _TicketActions(
                        isGenerating: _isGeneratingPdf,
                        onView: _viewTicket,
                        onDownload: _downloadTicket,
                        onShare: _shareTicket,
                      ),
                      const SizedBox(height: 16),
                      _PassengerCard(booking: b),
                      const SizedBox(height: 16),
                      _FareCard(booking: b),
                      const SizedBox(height: 24),
                      _BottomActions(booking: b),
                      const SizedBox(height: 32),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  STATUS BANNER
// ─────────────────────────────────────────────────────────────────────────────

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.isConfirmed});
  final bool isConfirmed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: isConfirmed ? const Color(0xFFEDF7ED) : const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color:
              isConfirmed ? const Color(0xFF81C784) : const Color(0xFFFFCC02),
          width: 1.2,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: isConfirmed
                  ? const Color(0xFF43A047)
                  : const Color(0xFFFFB300),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isConfirmed ? Icons.check_rounded : Icons.hourglass_top_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isConfirmed
                      ? 'Payment Successful'
                      : 'Waitlisted — Payment Received',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    color: isConfirmed
                        ? const Color(0xFF1B5E20)
                        : const Color(0xFF5D4037),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isConfirmed
                      ? 'Your train ticket has been booked successfully.'
                      : 'You are on the waitlist for this train.',
                  style: TextStyle(
                    fontSize: 12,
                    color: isConfirmed
                        ? const Color(0xFF388E3C)
                        : const Color(0xFF795548),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  TICKET CARD
// ─────────────────────────────────────────────────────────────────────────────

class _TicketCard extends StatelessWidget {
  const _TicketCard({required this.booking});
  final TrainBookingModel booking;

  String _stationCode(String station) {
    final match = RegExp(r'\(([^)]+)\)').firstMatch(station);
    return match?.group(1) ?? station.substring(0, 3).toUpperCase();
  }

  String _stationName(String station) =>
      station.replaceAll(RegExp(r'\s*\([^)]+\)\s*'), '').trim();

  String _shortDate(DateTime d) {
    const months = [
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
      'Dec'
    ];
    return '${d.day} ${months[d.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    final b = booking;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
              color: Color(0x141A2340), blurRadius: 20, offset: Offset(0, 6)),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: const BoxDecoration(
              color: Color(0xFF1A2340),
              borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(b.train.name,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 15)),
                      const SizedBox(height: 2),
                      Text('${b.train.number}  •  ${b.train.type}',
                          style: const TextStyle(
                              color: Colors.white54, fontSize: 11)),
                    ],
                  ),
                ),
                _StatusPill(status: b.status),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Row(
              children: [
                _StationBlock(
                  time: b.train.departureTime,
                  code: _stationCode(b.train.fromStation),
                  name: _stationName(b.train.fromStation),
                  align: CrossAxisAlignment.start,
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(b.train.duration,
                          style: const TextStyle(
                              fontSize: 10, color: Color(0xFF9AA4B5))),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 1.5,
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(colors: [
                                  Color(0xFF1A2340),
                                  Color(0xFFFF8C42)
                                ]),
                              ),
                            ),
                          ),
                          const Icon(Icons.arrow_forward_rounded,
                              size: 14, color: Color(0xFFFF8C42)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(b.train.direct ? 'Direct' : 'With change',
                          style: const TextStyle(
                              fontSize: 9, color: Color(0xFF9AA4B5))),
                    ],
                  ),
                ),
                _StationBlock(
                  time: b.train.arrivalTime,
                  code: _stationCode(b.train.toStation),
                  name: _stationName(b.train.toStation),
                  align: CrossAxisAlignment.end,
                ),
              ],
            ),
          ),
          _DashedDivider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _InfoChip(label: 'PNR', value: b.pnr, highlight: true),
                _InfoChip(label: 'Class', value: b.selectedFare.classCode),
                _InfoChip(label: 'PAX', value: '${b.travellers.length}'),
                _InfoChip(label: 'Date', value: _shortDate(b.query.travelDate)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StationBlock extends StatelessWidget {
  const _StationBlock({
    required this.time,
    required this.code,
    required this.name,
    required this.align,
  });
  final String time, code, name;
  final CrossAxisAlignment align;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: align,
      children: [
        Text(time,
            style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: Color(0xFF1A2340),
                height: 1)),
        const SizedBox(height: 3),
        Text(code,
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: Color(0xFFFF8C42))),
        Text(name,
            style: const TextStyle(fontSize: 9, color: Color(0xFF9AA4B5))),
      ],
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip(
      {required this.label, required this.value, this.highlight = false});
  final String label, value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 9,
                color: Color(0xFF9AA4B5),
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 3),
        Text(value,
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: highlight
                    ? const Color(0xFFFF8C42)
                    : const Color(0xFF1A2340))),
      ],
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    final isConfirmed = status == 'CONFIRMED';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isConfirmed ? const Color(0xFF43A047) : const Color(0xFFFFB300),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(status,
          style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 10,
              letterSpacing: 0.5)),
    );
  }
}

class _DashedDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
            width: 14,
            height: 14,
            decoration: const BoxDecoration(
                color: Color(0xFFF5F6FA), shape: BoxShape.circle)),
        Expanded(
          child: LayoutBuilder(builder: (context, constraints) {
            const dashWidth = 5.0, gap = 3.0;
            final count = (constraints.maxWidth / (dashWidth + gap)).floor();
            return Row(
              children: List.generate(
                count,
                (_) => Container(
                  width: dashWidth,
                  height: 1,
                  margin: const EdgeInsets.only(right: gap),
                  color: const Color(0xFFE0E6F0),
                ),
              ),
            );
          }),
        ),
        Container(
            width: 14,
            height: 14,
            decoration: const BoxDecoration(
                color: Color(0xFFF5F6FA), shape: BoxShape.circle)),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  TICKET ACTIONS
// ─────────────────────────────────────────────────────────────────────────────

class _TicketActions extends StatelessWidget {
  const _TicketActions({
    required this.isGenerating,
    required this.onView,
    required this.onDownload,
    required this.onShare,
  });
  final bool isGenerating;
  final VoidCallback onView, onDownload, onShare;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
              color: Color(0x0A1A2340), blurRadius: 12, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Ticket Options',
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF6B7A99),
                  letterSpacing: 0.5)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _ActionButton(
                  icon: Icons.visibility_rounded,
                  label: 'View\nTicket',
                  color: const Color(0xFF1A2340),
                  isLoading: isGenerating,
                  onTap: onView,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ActionButton(
                  icon: Icons.download_rounded,
                  label: 'Download\nTicket',
                  color: const Color(0xFF1565C0),
                  isLoading: isGenerating,
                  onTap: onDownload,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ActionButton(
                  icon: Icons.share_rounded,
                  label: 'Share\nTicket',
                  color: const Color(0xFF2E7D32),
                  isLoading: isGenerating,
                  onTap: onShare,
                ),
              ),
            ],
          ),
          if (isGenerating) ...[
            const SizedBox(height: 12),
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Color(0xFFFF8C42)),
                ),
                SizedBox(width: 8),
                Text('Generating PDF…',
                    style: TextStyle(fontSize: 12, color: Color(0xFF9AA4B5))),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.isLoading,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final Color color;
  final bool isLoading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: AnimatedOpacity(
        opacity: isLoading ? 0.5 : 1.0,
        duration: const Duration(milliseconds: 200),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: color.withOpacity(0.07),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.2), width: 1.2),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 6),
              Text(label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: color,
                      height: 1.3)),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  PASSENGER CARD
// ─────────────────────────────────────────────────────────────────────────────

class _PassengerCard extends StatelessWidget {
  const _PassengerCard({required this.booking});
  final TrainBookingModel booking;

  @override
  Widget build(BuildContext context) {
    final assignments = _seatAssignments(
        booking.travellers.length, booking.selectedFare.classCode);
    return _SectionCard(
      title: 'Passengers',
      icon: Icons.people_rounded,
      child: Column(
        children: booking.travellers.asMap().entries.map((e) {
          final seat = assignments[e.key];
          final isLast = e.key == booking.travellers.length - 1;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A2340),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Text('${e.key + 1}',
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 14)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(e.value.name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14,
                                  color: Color(0xFF1A2340))),
                          Text('${e.value.age} yrs  •  ${e.value.genderLabel}',
                              style: const TextStyle(
                                  fontSize: 12, color: Color(0xFF6B7A99))),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(seat.coach,
                            style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                                color: Color(0xFF1A2340))),
                        Text(seat.seat,
                            style: const TextStyle(
                                fontSize: 11, color: Color(0xFF9AA4B5))),
                      ],
                    ),
                  ],
                ),
              ),
              if (!isLast) const Divider(height: 1, color: Color(0xFFF0F4FF)),
            ],
          );
        }).toList(),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  FARE CARD
// ─────────────────────────────────────────────────────────────────────────────

class _FareCard extends StatelessWidget {
  const _FareCard({required this.booking});
  final TrainBookingModel booking;

  @override
  Widget build(BuildContext context) {
    final f = booking.selectedFare;
    final n = booking.travellers.length;
    return _SectionCard(
      title: 'Fare Details',
      icon: Icons.receipt_long_rounded,
      child: Column(
        children: [
          _FareRow(
              label: 'Base Fare  (${f.classCode} × $n)',
              amount: f.baseFare * n),
          if (f.cateringCharge > 0)
            _FareRow(label: 'Catering', amount: f.cateringCharge * n),
          if (f.reservationCharge > 0)
            _FareRow(label: 'Reservation', amount: f.reservationCharge * n),
          if (f.superfastCharge > 0)
            _FareRow(label: 'Superfast', amount: f.superfastCharge * n),
          if (f.tax > 0) _FareRow(label: 'Tax', amount: f.tax * n),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF1A2340),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total Amount Paid',
                    style: TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.w600,
                        fontSize: 13)),
                Text('₹${booking.totalAmount.toStringAsFixed(0)}',
                    style: const TextStyle(
                        color: Color(0xFFFF8C42),
                        fontWeight: FontWeight.w900,
                        fontSize: 20)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FareRow extends StatelessWidget {
  const _FareRow({required this.label, required this.amount});
  final String label;
  final double amount;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 13, color: Color(0xFF6B7A99))),
          Text('₹${amount.toStringAsFixed(0)}',
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1A2340))),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  BOTTOM ACTIONS
// ─────────────────────────────────────────────────────────────────────────────

class _BottomActions extends StatelessWidget {
  const _BottomActions({required this.booking});
  final TrainBookingModel booking;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const TrainBookingHistoryScreen()),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1A2340),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
              elevation: 0,
            ),
            icon: const Icon(Icons.history_rounded,
                color: Colors.white, size: 18),
            label: const Text('View My Bookings',
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15)),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFFBCC6D8), width: 1.4),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
            icon: const Icon(Icons.home_outlined,
                color: Color(0xFF6B7A99), size: 18),
            label: const Text('Back to Home',
                style: TextStyle(
                    color: Color(0xFF6B7A99),
                    fontWeight: FontWeight.w600,
                    fontSize: 15)),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  SECTION CARD WRAPPER
// ─────────────────────────────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  const _SectionCard(
      {required this.title, required this.icon, required this.child});
  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
              color: Color(0x0A1A2340), blurRadius: 12, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: const Color(0xFF1A2340)),
              const SizedBox(width: 7),
              Text(title,
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1A2340))),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  SEAT HELPERS
// ─────────────────────────────────────────────────────────────────────────────

class _SeatAssignment {
  const _SeatAssignment({required this.coach, required this.seat});
  final String coach, seat;
}

List<_SeatAssignment> _seatAssignments(int count, String classCode) {
  const pool = [
    '43 SL',
    '25 UB',
    '31 LB',
    '36 MB',
    '39 UB',
    '44 SL',
    '48 LB',
    '52 UB'
  ];
  final coach = _coachCode(classCode);
  return List.generate(
      count, (i) => _SeatAssignment(coach: coach, seat: pool[i % pool.length]));
}

String _coachCode(String c) {
  switch (c) {
    case '1A':
      return 'H1';
    case '2A':
      return 'A1';
    case '3A':
    case '3E':
      return 'B2';
    case 'CC':
      return 'C1';
    case 'SL':
      return 'S3';
    case '2S':
      return 'D2';
    default:
      return 'B2';
  }
}
