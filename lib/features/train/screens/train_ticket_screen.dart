import 'dart:io';

// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:cognexiai_safar/features/train/models/train_booking_model.dart';
import 'package:cognexiai_safar/features/train/screens/train_booking_history_screen.dart';
import 'package:cognexiai_safar/features/train/services/train_pdf_ticket_service.dart';

// ── Colour tokens ──────────────────────────────────────────────────────────
const _kOrange = Color(0xFFFF8C42);
const _kFaintOrange = Color(0xFFFFF1E8);
const _kPageBg = Color(0xFFFFF6F0);
const _kTextDark = Color(0xFF303030);
const _kTextMid = Color(0xFF6B7A99);
const _kTextLight = Color(0xFF9AA4B5);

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

  Future<Uint8List> _generatePdfBytes() async {
    final doc = await TrainPdfTicketService.buildDocument(b);
    return doc.save();
  }

  void _webDownloadAndOpen(Uint8List bytes, {bool openInTab = false}) {
    final blob = html.Blob([bytes], 'application/pdf');
    final url = html.Url.createObjectUrlFromBlob(blob);
    if (openInTab) {
      html.window.open(url, '_blank');
    } else {
      final anchor = html.AnchorElement(href: url)
        ..setAttribute('download', 'Ticket_${b.pnr}.pdf')
        ..click();
    }
    html.Url.revokeObjectUrl(url);
  }

  Future<String> _savePdfToTemp(Uint8List bytes) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/Ticket_${b.pnr}.pdf');
    await file.writeAsBytes(bytes);
    return file.path;
  }

  Future<void> _viewTicket() async {
    setState(() => _isGeneratingPdf = true);
    try {
      final bytes = await _generatePdfBytes();
      if (!mounted) return;
      if (kIsWeb) {
        _webDownloadAndOpen(bytes, openInTab: true);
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
        _webDownloadAndOpen(bytes, openInTab: false);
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
        try {
          await Share.shareXFiles(
            [
              XFile.fromData(bytes,
                  mimeType: 'application/pdf', name: 'Ticket_${b.pnr}.pdf')
            ],
            subject: 'Train Ticket - PNR ${b.pnr}',
            text: 'Here is your train ticket for ${b.train.name}.',
          );
        } catch (_) {
          _webDownloadAndOpen(bytes, openInTab: false);
          if (mounted) {
            _showSnack(
                'Ticket downloaded (share not supported on this browser)');
          }
        }
      } else {
        final path = await _savePdfToTemp(bytes);
        await Share.shareXFiles(
          [XFile(path, mimeType: 'application/pdf')],
          subject: 'Train Ticket - PNR ${b.pnr}',
          text: 'Here is your train ticket for ${b.train.name}.',
        );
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
        backgroundColor: isError ? const Color(0xFFB00020) : _kOrange,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kPageBg,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: SlideTransition(
            position: _slideAnim,
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  pinned: true,
                  expandedHeight: 60,
                  collapsedHeight: 60,
                  toolbarHeight: 60,
                  backgroundColor: Colors.white,
                  elevation: 0,
                  automaticallyImplyLeading: false,
                  flexibleSpace: FlexibleSpaceBar(
                    collapseMode: CollapseMode.none,
                    background: Container(
                      color: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.arrow_back_ios_new_rounded,
                              color: _kTextDark,
                              size: 20,
                            ),
                            onPressed: () => Navigator.pop(context),
                          ),
                          Expanded(
                            child: Text(
                              _isConfirmed
                                  ? 'Booking Confirmed!'
                                  : 'Waitlist Booking',
                              style: const TextStyle(
                                color: _kTextDark,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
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
                      const SizedBox(height: 14),
                      _TicketCard(booking: b),
                      const SizedBox(height: 14),
                      _TicketActions(
                        isGenerating: _isGeneratingPdf,
                        onView: _viewTicket,
                        onDownload: _downloadTicket,
                        onShare: _shareTicket,
                      ),
                      const SizedBox(height: 14),
                      _PassengerCard(booking: b),
                      const SizedBox(height: 14),
                      _FareCard(booking: b),
                      const SizedBox(height: 14),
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
// STATUS BANNER
// ─────────────────────────────────────────────────────────────────────────────
class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.isConfirmed});
  final bool isConfirmed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isConfirmed ? const Color(0xFFEDF7ED) : const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color:
              isConfirmed ? const Color(0xFF81C784) : const Color(0xFFFFCC02),
          width: 1.2,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: isConfirmed
                  ? const Color(0xFF43A047)
                  : const Color(0xFFFFB300),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isConfirmed ? Icons.check_rounded : Icons.hourglass_top_rounded,
              color: Colors.white,
              size: 17,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isConfirmed
                      ? 'Payment Successful'
                      : 'Waitlisted – Payment Received',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: isConfirmed
                        ? const Color(0xFF1B5E20)
                        : const Color(0xFF5D4037),
                  ),
                ),
                Text(
                  isConfirmed
                      ? 'Your train ticket has been booked successfully.'
                      : 'You are on the waitlist for this train.',
                  style: TextStyle(
                    fontSize: 11,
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
// TICKET CARD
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
              color: Color(0x101A2340), blurRadius: 16, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          // ── Card header – WHITE bg ──
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
              border: Border(
                bottom: BorderSide(color: Color(0xFFFFD9BF), width: 1),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(b.train.name,
                          style: const TextStyle(
                              color: _kTextDark,
                              fontWeight: FontWeight.w800,
                              fontSize: 15)),
                      const SizedBox(height: 2),
                      Text('${b.train.number}  ·  ${b.train.type}',
                          style:
                              const TextStyle(color: _kTextMid, fontSize: 11)),
                    ],
                  ),
                ),
                _StatusPill(status: b.status),
              ],
            ),
          ),

          // ── Journey row ──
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
                              fontSize: 10, color: _kTextLight)),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          Expanded(
                            child: Container(height: 1.5, color: _kOrange),
                          ),
                          const Icon(Icons.arrow_forward_rounded,
                              size: 14, color: _kOrange),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(b.train.direct ? 'Direct' : 'With change',
                          style:
                              const TextStyle(fontSize: 9, color: _kTextLight)),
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

          // ── Info chips ──
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _InfoChip(label: 'PNR', value: b.pnr),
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
                fontSize: 26,
                fontWeight: FontWeight.w400,
                color: _kTextDark,
                height: 1)),
        const SizedBox(height: 3),
        Text(code,
            style: const TextStyle(
                fontSize: 13, fontWeight: FontWeight.w700, color: _kTextDark)),
        Text(name, style: const TextStyle(fontSize: 9, color: _kTextLight)),
      ],
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label, required this.value});
  final String label, value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 9, color: _kTextLight, fontWeight: FontWeight.w600)),
        const SizedBox(height: 3),
        Text(value,
            style: const TextStyle(
                fontSize: 12, fontWeight: FontWeight.w700, color: _kTextDark)),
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
              fontWeight: FontWeight.w700,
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
            decoration:
                const BoxDecoration(color: _kPageBg, shape: BoxShape.circle)),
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
            decoration:
                const BoxDecoration(color: _kPageBg, shape: BoxShape.circle)),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// TICKET ACTIONS
// Same card style as Passengers: white bg, orange header label
// Buttons: WHITE bg, dark icon/text, orange border, orange press effect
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
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
              color: Color(0x08000000), blurRadius: 10, offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header matching Passengers section style ──
          Row(
            children: const [
              Icon(Icons.confirmation_num_rounded, size: 15, color: _kOrange),
              SizedBox(width: 6),
              Text('Ticket Options',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: _kOrange)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                  child: _ActionButton(
                      icon: Icons.visibility_rounded,
                      label: 'View\nTicket',
                      isLoading: isGenerating,
                      onTap: onView)),
              const SizedBox(width: 8),
              Expanded(
                  child: _ActionButton(
                      icon: Icons.download_rounded,
                      label: 'Download\nTicket',
                      isLoading: isGenerating,
                      onTap: onDownload)),
              const SizedBox(width: 8),
              Expanded(
                  child: _ActionButton(
                      icon: Icons.share_rounded,
                      label: 'Share\nTicket',
                      isLoading: isGenerating,
                      onTap: onShare)),
            ],
          ),
          if (isGenerating) ...[
            const SizedBox(height: 10),
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                    width: 13,
                    height: 13,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: _kOrange)),
                SizedBox(width: 8),
                Text('Generating PDF…',
                    style: TextStyle(fontSize: 11, color: _kTextLight)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ACTION BUTTON
// Default: white bg, dark icon/text, orange border (1.5px)
// Pressed:  faint orange bg fill, deeper orange border, border radius glow
// ─────────────────────────────────────────────────────────────────────────────
class _ActionButton extends StatefulWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.isLoading,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final bool isLoading;
  final VoidCallback onTap;

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.isLoading ? null : widget.onTap,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        decoration: BoxDecoration(
          // pressed → faint orange tint; normal → pure white
          color: _pressed ? _kFaintOrange : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            // pressed → full orange border; normal → soft orange border
            color: _pressed ? _kOrange : const Color(0xFFFFD0B0),
            width: _pressed ? 2.0 : 1.5,
          ),
          // pressed → orange glow shadow for "hover radius" effect
          boxShadow: _pressed
              ? [
                  BoxShadow(
                    color: _kOrange.withOpacity(0.25),
                    blurRadius: 8,
                    spreadRadius: 1,
                  )
                ]
              : [],
        ),
        child: Opacity(
          opacity: widget.isLoading ? 0.5 : 1.0,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // icon: dark normally, orange when pressed
              Icon(widget.icon,
                  color: _pressed ? _kOrange : _kTextDark, size: 20),
              const SizedBox(height: 5),
              Text(widget.label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      // text: dark normally, orange when pressed
                      color: _pressed ? _kOrange : _kTextDark,
                      height: 1.3)),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// PASSENGER CARD – orange badge, white text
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
                padding: const EdgeInsets.symmetric(vertical: 9),
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: _kOrange,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: const Color(0xFFE07830), width: 1),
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
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                  color: _kTextDark)),
                          Text('${e.value.age} yrs  ·  ${e.value.genderLabel}',
                              style: const TextStyle(
                                  fontSize: 12, color: _kTextMid)),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(seat.coach,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                color: _kTextDark)),
                        Text(seat.seat,
                            style: const TextStyle(
                                fontSize: 11, color: _kTextLight)),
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
// FARE CARD – Total row: full-width orange bg flush to card bottom
// ─────────────────────────────────────────────────────────────────────────────
class _FareCard extends StatelessWidget {
  const _FareCard({required this.booking});
  final TrainBookingModel booking;

  @override
  Widget build(BuildContext context) {
    final f = booking.selectedFare;
    final n = booking.travellers.length;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
              color: Color(0x08000000), blurRadius: 10, offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
            child: Row(
              children: const [
                Icon(Icons.receipt_long_rounded, size: 15, color: _kOrange),
                SizedBox(width: 6),
                Text('Fare Details',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: _kOrange)),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Column(
              children: [
                _FareRow(
                    label: 'Base Fare  (${f.classCode} x $n)',
                    amount: f.baseFare * n),
                if (f.cateringCharge > 0)
                  _FareRow(label: 'Catering', amount: f.cateringCharge * n),
                if (f.reservationCharge > 0)
                  _FareRow(
                      label: 'Reservation', amount: f.reservationCharge * n),
                if (f.superfastCharge > 0)
                  _FareRow(label: 'Superfast', amount: f.superfastCharge * n),
                if (f.tax > 0) _FareRow(label: 'Tax', amount: f.tax * n),
              ],
            ),
          ),
          const SizedBox(height: 10),
          // ── Total Amount Paid – orange, flush bottom ──
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: const BoxDecoration(
              color: _kOrange,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total Amount Paid',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 13)),
                Text('Rs.${booking.totalAmount.toStringAsFixed(0)}',
                    style: const TextStyle(
                        color: Colors.white,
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
          Text(label, style: const TextStyle(fontSize: 13, color: _kTextMid)),
          Text('Rs.${amount.toStringAsFixed(0)}',
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: _kTextDark)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// BOTTOM ACTIONS
// Same style as _ActionButton: white bg, dark icon/text, orange border,
// faint orange + glow on press
// ─────────────────────────────────────────────────────────────────────────────
class _BottomActions extends StatelessWidget {
  const _BottomActions({required this.booking});
  final TrainBookingModel booking;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _BottomActionButton(
            icon: Icons.history_rounded,
            label: 'View Bookings',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const TrainBookingHistoryScreen()),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _BottomActionButton(
            icon: Icons.home_outlined,
            label: 'Back to Home',
            onTap: () => Navigator.of(context).popUntil((r) => r.isFirst),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// BOTTOM ACTION BUTTON  –  mirrors _ActionButton style exactly
// white bg, dark text+icon, orange border, orange glow + faint bg on press
// ─────────────────────────────────────────────────────────────────────────────
class _BottomActionButton extends StatefulWidget {
  const _BottomActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  State<_BottomActionButton> createState() => _BottomActionButtonState();
}

class _BottomActionButtonState extends State<_BottomActionButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        height: 44,
        decoration: BoxDecoration(
          // pressed → faint orange tint; normal → pure white
          color: _pressed ? _kFaintOrange : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _pressed ? _kOrange : const Color(0xFFFFD0B0),
            width: _pressed ? 2.0 : 1.5,
          ),
          // pressed → orange glow for "hover radius" effect
          boxShadow: _pressed
              ? [
                  BoxShadow(
                    color: _kOrange.withOpacity(0.25),
                    blurRadius: 8,
                    spreadRadius: 1,
                  )
                ]
              : [],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(widget.icon,
                // icon: dark normally, orange when pressed
                color: _pressed ? _kOrange : _kTextDark,
                size: 16),
            const SizedBox(width: 6),
            Text(widget.label,
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    // text: dark normally, orange when pressed
                    color: _pressed ? _kOrange : _kTextDark)),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SECTION CARD WRAPPER
// ─────────────────────────────────────────────────────────────────────────────
class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });
  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
              color: Color(0x08000000), blurRadius: 10, offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: _kOrange),
              const SizedBox(width: 6),
              Text(title,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: _kOrange)),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SEAT HELPERS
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
