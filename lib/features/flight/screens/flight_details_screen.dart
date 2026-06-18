import 'package:flutter/material.dart';

import 'flight_seat_selection_screen.dart';

class FlightDetailsScreen extends StatefulWidget {
  final String airline;
  final String flightCode;
  final String from;
  final String to;
  final String departTime;
  final String arriveTime;
  final String duration;
  final String stops;
  final String price;
  final String date;
  final String travellerClass;

  const FlightDetailsScreen({
    super.key,
    required this.airline,
    required this.flightCode,
    required this.from,
    required this.to,
    required this.departTime,
    required this.arriveTime,
    required this.duration,
    required this.stops,
    required this.price,
    required this.date,
    required this.travellerClass,
  });

  @override
  State<FlightDetailsScreen> createState() => _FlightDetailsScreenState();
}

class _FareOption {
  final String id;
  final String title;
  final int amount;
  final List<String> benefits;

  const _FareOption({
    required this.id,
    required this.title,
    required this.amount,
    required this.benefits,
  });
}

class _FlightDetailsScreenState extends State<FlightDetailsScreen> {
  static const String _rupee = '\u20B9';
  static const Color _screenBackground = Color(0xFFE3F2FD);
  static const Color _primaryBlue = Color(0xFF1E88E5);
  static const Color _softBorderBlue = Color(0xFFBBDEFB);
  static const Color _cardBorder = Color(0xFFD5E8F8);
  static const Color _primaryText = Color(0xFF212121);
  static const Color _secondaryText = Color(0xFF757575);
  static const Color _success = Color(0xFF4CAF50);
  static const Color _warning = Color(0xFFFF9800);

  late final int _baseFare;
  late final List<_FareOption> _fareOptions;
  int _selectedFareIndex = 0;

  _FareOption get _selectedFare => _fareOptions[_selectedFareIndex];
  bool get _isNonStop => widget.stops.toLowerCase().contains('non-stop');

  @override
  void initState() {
    super.initState();
    _baseFare = _toAmount(widget.price, fallback: 5499);
    _fareOptions = [
      _FareOption(
        id: 'saver',
        title: 'Saver',
        amount: _baseFare,
        benefits: const [
          'Lowest price',
          'Cabin baggage included',
          'No refund',
        ],
      ),
      _FareOption(
        id: 'flexi',
        title: 'Flexi',
        amount: _baseFare + 499,
        benefits: const [
          'Date change allowed',
          'Priority support',
          'Lower cancellation fee',
        ],
      ),
      _FareOption(
        id: 'premium',
        title: 'Premium',
        amount: _baseFare + 1299,
        benefits: const [
          'Refund available',
          'Meals included',
          'Extra check-in baggage',
        ],
      ),
    ];
  }

  int _toAmount(String raw, {int fallback = 0}) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(digits) ?? fallback;
  }

  String _formatPrice(int amount) {
    final value = amount.toString();
    if (value.length <= 3) {
      return '$_rupee$value';
    }

    final lastThree = value.substring(value.length - 3);
    String leading = value.substring(0, value.length - 3);
    final parts = <String>[];

    while (leading.length > 2) {
      parts.insert(0, leading.substring(leading.length - 2));
      leading = leading.substring(0, leading.length - 2);
    }
    if (leading.isNotEmpty) {
      parts.insert(0, leading);
    }

    return '$_rupee${parts.join(',')},$lastThree';
  }

  String _airportCode(String city) {
    const cityMap = <String, String>{
      'new delhi': 'DEL',
      'delhi': 'DEL',
      'mumbai': 'BOM',
      'bengaluru': 'BLR',
      'bangalore': 'BLR',
      'hyderabad': 'HYD',
      'chennai': 'MAA',
      'kolkata': 'CCU',
      'pune': 'PNQ',
      'goa': 'GOI',
      'ahmedabad': 'AMD',
      'jaipur': 'JAI',
    };

    final value = city.trim();
    if (value.isEmpty) {
      return '---';
    }
    if (RegExp(r'^[A-Za-z]{3}$').hasMatch(value)) {
      return value.toUpperCase();
    }
    final mapped = cityMap[value.toLowerCase()];
    if (mapped != null) {
      return mapped;
    }
    final letters = value.replaceAll(RegExp(r'[^A-Za-z]'), '').toUpperCase();
    if (letters.length >= 3) {
      return letters.substring(0, 3);
    }
    return letters.padRight(3, 'X');
  }

  void _showOfferDetailsSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 20),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD5DFED),
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Flexi Upgrade Offer',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: _primaryText,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Pay only ${_rupee}499 extra and unlock date change support with lower cancellation charges.',
                  style: const TextStyle(
                    fontSize: 13,
                    color: _secondaryText,
                    height: 1.35,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                _offerDetailPoint(
                  'One free date change window (fare diff extra).',
                ),
                _offerDetailPoint('Priority support for flight modifications.'),
                _offerDetailPoint(
                  'Reduced cancellation penalties vs Saver fare.',
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      shadowColor: Colors.transparent,
                      backgroundColor: _primaryBlue,
                      foregroundColor: Colors.white,
                      overlayColor: Colors.white.withValues(alpha: 0.08),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Got it',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _proceedToAddons() {
    Navigator.push(
      context,
      MaterialPageRoute(
        settings: RouteSettings(
          arguments: <String, dynamic>{
            'airline': widget.airline,
            'flightCode': widget.flightCode,
            'from': widget.from,
            'to': widget.to,
            'departTime': widget.departTime,
            'arriveTime': widget.arriveTime,
            'duration': widget.duration,
            'date': widget.date,
            'travellerClass': widget.travellerClass,
            'baseAmount': _selectedFare.amount,
            'fareType': _selectedFare.title,
          },
        ),
        builder: (_) => const FlightSeatSelectionScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomSafeInset = MediaQuery.of(context).padding.bottom;
    return Scaffold(
      backgroundColor: _screenBackground,
      appBar: AppBar(
        title: const Text(
          'Flight Details',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: Colors.white,
        foregroundColor: _primaryText,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      bottomNavigationBar: _buildStickyFooter(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(0, 14, 0, 16),
        child: Column(
          children: [
            _buildFlightSummaryCard(),
            const SizedBox(height: 12),
            _buildFlightInfoCard(),
            const SizedBox(height: 12),
            _buildFareOptionsCard(),
            const SizedBox(height: 12),
            _buildOfferBanner(),
            const SizedBox(height: 12),
            _buildImportantInfoCard(),
            SizedBox(height: 118 + bottomSafeInset),
          ],
        ),
      ),
    );
  }

  Widget _buildFlightSummaryCard() {
    return _sectionCard(
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 14),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _softBorderBlue),
                ),
                child: const Icon(
                  Icons.flight_rounded,
                  size: 19,
                  color: _primaryBlue,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.airline,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: _primaryText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.flightCode,
                      style: const TextStyle(
                        fontSize: 11,
                        color: _secondaryText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: _pill(
                    label: widget.date,
                    foreground: _primaryBlue,
                    background: Colors.white,
                    border: _softBorderBlue,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _timeCity(
                time: widget.departTime,
                city: widget.from,
                code: _airportCode(widget.from),
                isEnd: false,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    children: [
                      Text(
                        widget.duration,
                        style: const TextStyle(
                          fontSize: 11,
                          color: _secondaryText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _timelineDot(active: true),
                          Expanded(child: _timelineLine()),
                          const Icon(
                            Icons.flight_rounded,
                            color: _primaryBlue,
                            size: 16,
                          ),
                          Expanded(child: _timelineLine()),
                          _timelineDot(active: false),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _pill(
                        label: widget.stops,
                        foreground: _isNonStop ? _success : _warning,
                        background: Colors.white,
                        border: (_isNonStop ? _success : _warning).withValues(
                          alpha: 0.34,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              _timeCity(
                time: widget.arriveTime,
                city: widget.to,
                code: _airportCode(widget.to),
                isEnd: true,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFlightInfoCard() {
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeading('Flight Info'),
          const SizedBox(height: 11),
          Row(
            children: [
              Expanded(child: _infoChip('Stops', widget.stops)),
              const SizedBox(width: 8),
              Expanded(child: _infoChip('Duration', widget.duration)),
              const SizedBox(width: 8),
              Expanded(child: _infoChip('Cabin', widget.travellerClass)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFareOptionsCard() {
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeading('Choose Fare'),
          const SizedBox(height: 12),
          ...List.generate(_fareOptions.length, (index) {
            final option = _fareOptions[index];
            final selected = _selectedFareIndex == index;

            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _selectedFareIndex = index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                curve: Curves.easeOut,
                margin: EdgeInsets.only(
                  bottom: index == _fareOptions.length - 1 ? 0 : 10,
                ),
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: selected ? _primaryBlue : _cardBorder,
                    width: selected ? 1.5 : 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: _primaryBlue.withValues(
                        alpha: selected ? 0.08 : 0.025,
                      ),
                      blurRadius: selected ? 12 : 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _selectionIndicator(selected),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  option.title,
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w800,
                                    color:
                                        selected ? _primaryBlue : _primaryText,
                                  ),
                                ),
                              ),
                              Text(
                                _formatPrice(option.amount),
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                  color: _primaryBlue,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ...option.benefits.map(
                            (benefit) => Padding(
                              padding: const EdgeInsets.only(bottom: 3),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 4,
                                    height: 4,
                                    margin: const EdgeInsets.only(top: 6),
                                    decoration: const BoxDecoration(
                                      color: _softBorderBlue,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 7),
                                  Expanded(
                                    child: Text(
                                      benefit,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: _secondaryText,
                                        fontWeight: FontWeight.w600,
                                        height: 1.25,
                                      ),
                                    ),
                                  ),
                                ],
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
          }),
        ],
      ),
    );
  }

  Widget _buildOfferBanner() {
    final showUpgrade = _selectedFare.id == 'saver';

    return _sectionCard(
      padding: const EdgeInsets.all(12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _showOfferDetailsSheet,
          borderRadius: BorderRadius.circular(14),
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          child: Ink(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _cardBorder),
            ),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: _screenBackground.withValues(alpha: 0.72),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.local_offer_rounded,
                    color: _primaryBlue,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    showUpgrade
                        ? 'Upgrade to Flexi @ ${_rupee}499'
                        : 'You are viewing premium fare benefits',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: _primaryBlue,
                    ),
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: _secondaryText,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImportantInfoCard() {
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeading('Important Info'),
          const SizedBox(height: 11),
          _infoRow(
            icon: Icons.luggage_rounded,
            title: 'Baggage',
            value: 'Cabin 7 kg, Check-in up to 15 kg included',
          ),
          const SizedBox(height: 10),
          _infoRow(
            icon: Icons.policy_rounded,
            title: 'Cancellation',
            value: 'Saver non-refundable, Flexi/Premium have refund options',
          ),
        ],
      ),
    );
  }

  Widget _timeCity({
    required String time,
    required String city,
    required String code,
    required bool isEnd,
  }) {
    return SizedBox(
      width: 82,
      child: Column(
        crossAxisAlignment:
            isEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Text(
            time,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: _primaryText,
              height: 1,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            code,
            textAlign: isEnd ? TextAlign.end : TextAlign.start,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w900,
              color: _primaryText,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            city,
            textAlign: isEnd ? TextAlign.end : TextAlign.start,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: _secondaryText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoChip(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: _cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontSize: 9.5,
              color: _primaryBlue,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              color: _primaryText,
              fontWeight: FontWeight.w800,
              height: 1.15,
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _cardBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: _screenBackground.withValues(alpha: 0.72),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 16, color: _primaryBlue),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: _primaryText,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 12,
                    color: _secondaryText,
                    fontWeight: FontWeight.w600,
                    height: 1.28,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStickyFooter() {
    return Container(
      padding: EdgeInsets.fromLTRB(
        12,
        8,
        12,
        10 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: const BoxDecoration(
        color: _screenBackground,
        border: Border(top: BorderSide(color: _softBorderBlue)),
      ),
      child: SafeArea(
        top: false,
        bottom: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: _cardBorder),
            boxShadow: [
              BoxShadow(
                color: _primaryBlue.withValues(alpha: 0.08),
                blurRadius: 18,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _selectedFare.title,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: _secondaryText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _formatPrice(_selectedFare.amount),
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                        color: _primaryBlue,
                        height: 1,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: _proceedToAddons,
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    shadowColor: Colors.transparent,
                    backgroundColor: _primaryBlue,
                    foregroundColor: Colors.white,
                    overlayColor: Colors.white.withValues(alpha: 0.08),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    'Continue ${_formatPrice(_selectedFare.amount)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w900,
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

  Widget _sectionCard({
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(14),
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _cardBorder),
        boxShadow: [
          BoxShadow(
            color: _primaryBlue.withValues(alpha: 0.055),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _sectionHeading(String title) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 14,
          decoration: BoxDecoration(
            color: _primaryBlue,
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: _primaryText,
          ),
        ),
      ],
    );
  }

  Widget _pill({
    required String label,
    required Color foreground,
    required Color background,
    required Color border,
  }) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 126),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          color: foreground,
        ),
      ),
    );
  }

  Widget _timelineLine() {
    return Container(
      height: 1.4,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: _softBorderBlue,
        borderRadius: BorderRadius.circular(30),
      ),
    );
  }

  Widget _timelineDot({required bool active}) {
    return Container(
      width: active ? 8 : 7,
      height: active ? 8 : 7,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(
          color: active ? _primaryBlue : _softBorderBlue,
          width: active ? 2 : 1.5,
        ),
      ),
    );
  }

  Widget _selectionIndicator(bool selected) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? _primaryBlue : _softBorderBlue,
          width: selected ? 1.6 : 1.2,
        ),
      ),
      child: selected
          ? const Icon(Icons.check_rounded, size: 14, color: _primaryBlue)
          : null,
    );
  }

  Widget _offerDetailPoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Icon(
              Icons.check_circle_rounded,
              size: 16,
              color: _primaryBlue,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 12.5,
                color: _secondaryText,
                fontWeight: FontWeight.w600,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
