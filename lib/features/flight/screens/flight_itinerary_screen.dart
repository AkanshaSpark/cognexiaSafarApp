import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class FlightItineraryScreen extends StatefulWidget {
  final String journeyDetails;
  final String totalAmount;
  final String airline;
  final String flightCode;
  final String from;
  final String to;
  final String departTime;
  final String arriveTime;
  final String duration;
  final String date;
  final String stops;
  final List<Map<String, String>> passengers;
  final Map<String, String> selectedAddons;

  const FlightItineraryScreen({
    super.key,
    required this.journeyDetails,
    required this.totalAmount,
    this.airline = 'Flight',
    this.flightCode = 'N/A',
    this.from = 'Origin',
    this.to = 'Destination',
    this.departTime = '--:--',
    this.arriveTime = '--:--',
    this.duration = '--',
    this.date = '',
    this.stops = 'Non-stop',
    this.passengers = const <Map<String, String>>[],
    this.selectedAddons = const <String, String>{},
  });

  @override
  State<FlightItineraryScreen> createState() => _FlightItineraryScreenState();
}

class _FlightItineraryScreenState extends State<FlightItineraryScreen> {
  bool _showScreen = false;
  bool _showHeader = false;
  bool _showBoardingPass = false;
  bool _showPassengers = false;
  bool _showAddons = false;
  bool _showFare = false;
  bool _showQr = false;

  String get _pnr =>
      'PNR${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
  String get _bookingId =>
      'BK${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}';

  List<Map<String, String>> get _safePassengers {
    if (widget.passengers.isNotEmpty) return widget.passengers;
    return const [
      {'name': 'Traveller 1', 'type': 'Adult'},
      {'name': 'Traveller 2', 'type': 'Adult'},
    ];
  }

  String get _seat => widget.selectedAddons['seat'] ?? 'Not selected';
  String get _meal => widget.selectedAddons['meal'] ?? 'Not selected';
  String get _baggage => widget.selectedAddons['baggage'] ?? 'Standard';

  @override
  void initState() {
    super.initState();
    _runEntryAnimation();
  }

  Future<void> _runEntryAnimation() async {
    await Future<void>.delayed(const Duration(milliseconds: 40));
    if (!mounted) return;
    setState(() => _showScreen = true);

    Future<void> showAfter(int ms, VoidCallback setter) async {
      await Future<void>.delayed(Duration(milliseconds: ms));
      if (!mounted) return;
      setState(setter);
    }

    await showAfter(80, () => _showHeader = true);
    await showAfter(80, () => _showBoardingPass = true);
    await showAfter(80, () => _showQr = true);
    await showAfter(80, () => _showPassengers = true);
    await showAfter(80, () => _showAddons = true);
    await showAfter(80, () => _showFare = true);
  }

  String _seatForPassenger(int index) {
    if (_seat != 'Not selected' && index == 0) return _seat;
    const seatLetters = ['A', 'C', 'D', 'F'];
    return '${12 + index}${seatLetters[index % seatLetters.length]}';
  }

  Future<void> _simulateDownloadTicket(BuildContext context) async {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return const AlertDialog(
          content: Row(
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2.2),
              ),
              SizedBox(width: 12),
              Text(
                'Generating Ticket...',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        );
      },
    );
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    if (!context.mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Ticket downloaded')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F7FC),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Flight Itinerary'),
        backgroundColor: FlightBrandColors.primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: AnimatedOpacity(
        opacity: _showScreen ? 1 : 0,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOut,
        child: AnimatedSlide(
          offset: _showScreen ? Offset.zero : const Offset(0, 0.03),
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeOutCubic,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _staggerSection(_showHeader, _buildSuccessHeader()),
                const SizedBox(height: 14),
                _buildTicketCard(),
                const SizedBox(height: 14),
                _buildTicketActions(context),
                const SizedBox(height: 14),
                _buildBottomActions(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _staggerSection(bool visible, Widget child) {
    return AnimatedOpacity(
      opacity: visible ? 1 : 0,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOut,
      child: AnimatedSlide(
        offset: visible ? Offset.zero : const Offset(0, 0.03),
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
        child: child,
      ),
    );
  }

  Widget _buildSuccessHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.check_circle_rounded,
              color: Colors.green.shade600,
              size: 24,
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Booking Confirmed',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Your e-ticket is ready for travel',
                  style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.green.shade200),
            ),
            child: Text(
              'CONFIRMED âœ…',
              style: TextStyle(
                color: Colors.green.shade700,
                fontWeight: FontWeight.w800,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTicketCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          _staggerSection(_showBoardingPass, _buildBoardingPassTopSection()),
          _buildBoardingPassDivider(),
          _staggerSection(_showBoardingPass, _buildBoardingPassBottomSection()),
          _dashedDivider(),
          _staggerSection(
            _showPassengers,
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle('Passenger Details'),
                  const SizedBox(height: 10),
                  ..._safePassengers.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final p = entry.value;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: FlightBrandColors.primaryBlue,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  p['name'] ?? 'Traveller',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                                Text(
                                  p['type'] ?? 'Adult',
                                  style: TextStyle(
                                    color: Colors.blueGrey.shade600,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            'Seat ${_seatForPassenger(idx)}',
                            style: const TextStyle(
                              color: FlightBrandColors.primaryBlue,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          _dashedDivider(),
          _staggerSection(
            _showAddons,
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle('Add-ons'),
                  const SizedBox(height: 10),
                  _rowItem('Seat', _seat),
                  _rowItem('Meal', _meal),
                  _rowItem('Baggage', _baggage),
                ],
              ),
            ),
          ),
          _dashedDivider(),
          _staggerSection(
            _showFare,
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle('Fare Summary'),
                  const SizedBox(height: 10),
                  _rowItem('Base fare', 'Included in payment'),
                  _rowItem('Add-ons', 'As selected'),
                  const SizedBox(height: 6),
                  Divider(color: Colors.grey.shade200),
                  const SizedBox(height: 6),
                  _rowItem('Total paid', widget.totalAmount, highlight: true),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBoardingPassTopSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: FlightBrandColors.primaryBlue.withValues(alpha: 0.08),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  children: [
                    _metaTile('PNR', _pnr, highlight: true, large: true),
                    const SizedBox(height: 8),
                    _metaTile('Booking ID', _bookingId),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Text(
                  'CONFIRMED',
                  style: TextStyle(
                    color: Colors.green.shade700,
                    fontWeight: FontWeight.w800,
                    fontSize: 10.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _sectionTitle('Flight Info'),
          const SizedBox(height: 10),
          Row(
            children: [
              _timeBlock(widget.departTime, widget.from, CrossAxisAlignment.start),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      widget.duration,
                      style: TextStyle(
                        color: Colors.blueGrey.shade600,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                          child: Divider(
                            thickness: 1,
                            color: Colors.blueGrey.shade200,
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 6),
                          child: Icon(
                            Icons.flight_rounded,
                            color: FlightBrandColors.primaryBlue,
                            size: 16,
                          ),
                        ),
                        Expanded(
                          child: Divider(
                            thickness: 1,
                            color: Colors.blueGrey.shade200,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      widget.stops,
                      style: TextStyle(
                        color: Colors.orange.shade700,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              _timeBlock(widget.arriveTime, widget.to, CrossAxisAlignment.end),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                Icons.flight_takeoff_rounded,
                size: 16,
                color: Colors.blueGrey.shade700,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${widget.airline}  â€¢  ${widget.flightCode}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                    fontSize: 12,
                  ),
                ),
              ),
              Text(
                widget.date.isEmpty ? 'Date N/A' : widget.date,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.blueGrey.shade600,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBoardingPassDivider() {
    return SizedBox(
      height: 24,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            left: -12,
            child: Container(
              width: 24,
              height: 24,
              decoration: const BoxDecoration(
                color: Color(0xFFF3F7FC),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            right: -12,
            child: Container(
              width: 24,
              height: 24,
              decoration: const BoxDecoration(
                color: Color(0xFFF3F7FC),
                shape: BoxShape.circle,
              ),
            ),
          ),
          _dashedDivider(),
        ],
      ),
    );
  }

  Widget _buildBoardingPassBottomSection() {
    final firstPassenger = _safePassengers.first;
    final firstSeat = _seatForPassenger(0);

    Widget detailItem(
      IconData icon,
      String label,
      String value, {
      bool highlight = false,
    }) {
      return Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: highlight
                ? FlightBrandColors.primaryBlue.withValues(alpha: 0.1)
                : const Color(0xFFF7FAFF),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: highlight
                  ? FlightBrandColors.primaryBlue.withValues(alpha: 0.4)
                  : const Color(0xFFDDE8F5),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 14, color: FlightBrandColors.primaryBlue),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: Colors.blueGrey.shade600,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  color: highlight ? FlightBrandColors.primaryBlue : AppTheme.textPrimary,
                  fontSize: highlight ? 13 : 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Boarding Pass'),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF7FAFF),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFDDE8F5)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        firstPassenger['name'] ?? 'Traveller',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      Text(
                        firstPassenger['type'] ?? 'Adult',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.blueGrey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: FlightBrandColors.primaryBlue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: FlightBrandColors.primaryBlue.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Text(
                    firstSeat,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: FlightBrandColors.primaryBlue,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              detailItem(Icons.door_sliding_rounded, 'Gate', 'G12', highlight: true),
              const SizedBox(width: 8),
              detailItem(Icons.apartment_rounded, 'Terminal', 'T2'),
              const SizedBox(width: 8),
              detailItem(
                Icons.schedule_rounded,
                'Boarding',
                '08:30 AM',
                highlight: true,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.center,
            child: _buildQrPlaceholder(
              passengerName: firstPassenger['name'] ?? 'Traveller',
              seatNumber: firstSeat,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQrPlaceholder({
    required String passengerName,
    required String seatNumber,
  }) {
    bool isFinderZone(int row, int col, int startRow, int startCol) {
      final inBox = row >= startRow &&
          row < startRow + 7 &&
          col >= startCol &&
          col < startCol + 7;
      if (!inBox) return false;
      final edge = row == startRow ||
          row == startRow + 6 ||
          col == startCol ||
          col == startCol + 6;
      final center = row >= startRow + 2 &&
          row <= startRow + 4 &&
          col >= startCol + 2 &&
          col <= startCol + 4;
      return edge || center;
    }

    bool isDarkCell(int row, int col) {
      if (isFinderZone(row, col, 0, 0) ||
          isFinderZone(row, col, 0, 14) ||
          isFinderZone(row, col, 14, 0)) {
        return true;
      }
      final seed = ((row * 17) + (col * 31) + 13) % 7;
      return seed < 3;
    }

    return AnimatedScale(
      scale: _showQr ? 1.0 : 0.92,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
      child: AnimatedOpacity(
        opacity: _showQr ? 1 : 0,
        duration: const Duration(milliseconds: 320),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 116,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFCFDDEE), width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: SizedBox(
                width: 96,
                height: 96,
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 21 * 21,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 21,
                  ),
                  itemBuilder: (_, index) {
                    final row = index ~/ 21;
                    final col = index % 21;
                    final dark = isDarkCell(row, col);
                    return Container(
                      margin: const EdgeInsets.all(0.2),
                      color: dark ? Colors.black : Colors.white,
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Scan at Airport',
              style: TextStyle(
                color: Colors.blueGrey.shade700,
                fontWeight: FontWeight.w700,
                fontSize: 10.5,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              passengerName,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            Text(
              'Seat $seatNumber',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Colors.blueGrey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTicketActions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ScaleOnPress(
            child: OutlinedButton.icon(
              onPressed: () => _simulateDownloadTicket(context),
              icon: const Icon(Icons.download_rounded, size: 18),
              label: const Text('Download Ticket'),
              style: OutlinedButton.styleFrom(
                foregroundColor: FlightBrandColors.primaryBlue,
                side: const BorderSide(color: FlightBrandColors.primaryBlue),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ScaleOnPress(
            child: OutlinedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Ticket share sheet opened (simulation)'),
                  ),
                );
              },
              icon: const Icon(Icons.share_rounded, size: 18),
              label: const Text('Share Ticket'),
              style: OutlinedButton.styleFrom(
                foregroundColor: FlightBrandColors.primaryBlue,
                side: const BorderSide(color: FlightBrandColors.primaryBlue),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomActions(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: FlightBrandColors.primaryBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 0,
            ),
            child: const Text(
              'Back to Home',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: TextButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('My Bookings integration coming soon')),
              );
            },
            icon: const Icon(Icons.folder_open_rounded),
            label: const Text('View My Bookings'),
            style: TextButton.styleFrom(
              foregroundColor: FlightBrandColors.primaryBlue,
              padding: const EdgeInsets.symmetric(vertical: 10),
            ),
          ),
        ),
      ],
    );
  }

  Widget _metaTile(
    String label,
    String value, {
    bool highlight = false,
    bool large = false,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: Colors.blueGrey.shade600,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: large ? 16 : 13,
              fontWeight: FontWeight.w800,
              color: highlight ? FlightBrandColors.primaryBlue : AppTheme.textPrimary,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _timeBlock(String time, String city, CrossAxisAlignment alignment) {
    return Column(
      crossAxisAlignment: alignment,
      children: [
        Text(
          time,
          style: const TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.w800,
            color: AppTheme.textPrimary,
          ),
        ),
        SizedBox(
          width: 86,
          child: Text(
            city,
            textAlign:
                alignment == CrossAxisAlignment.end ? TextAlign.end : TextAlign.start,
            style: TextStyle(
              fontSize: 12,
              color: Colors.blueGrey.shade600,
              fontWeight: FontWeight.w600,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _rowItem(String label, String value, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: Colors.blueGrey.shade700,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: highlight ? 18 : 13,
              fontWeight: FontWeight.w800,
              color: highlight ? FlightBrandColors.primaryBlue : AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w800,
        color: AppTheme.textPrimary,
      ),
    );
  }

  Widget _dashedDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: List.generate(
          36,
          (index) => Expanded(
            child: Container(
              height: 1,
              color: index.isEven ? Colors.blueGrey.shade200 : Colors.transparent,
            ),
          ),
        ),
      ),
    );
  }
}

class _ScaleOnPress extends StatefulWidget {
  final Widget child;

  const _ScaleOnPress({required this.child});

  @override
  State<_ScaleOnPress> createState() => _ScaleOnPressState();
}

class _ScaleOnPressState extends State<_ScaleOnPress> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.985 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}
