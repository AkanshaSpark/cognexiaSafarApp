import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class FlightSeatSelectionScreen extends StatefulWidget {
  final WidgetBuilder? mealSelectionBuilder;
  final int windowSeatPrice;
  final int aisleSeatPrice;
  final int middleSeatPrice;

  const FlightSeatSelectionScreen({
    super.key,
    this.mealSelectionBuilder,
    this.windowSeatPrice = 850,
    this.aisleSeatPrice = 700,
    this.middleSeatPrice = 550,
  });

  @override
  State<FlightSeatSelectionScreen> createState() =>
      _FlightSeatSelectionScreenState();
}

class _FlightSeatSelectionScreenState extends State<FlightSeatSelectionScreen> {
  static const List<String> _seatColumns = <String>[
    'A',
    'B',
    'C',
    'D',
    'E',
    'F'
  ];
  static const int _totalRows = 20;
  static const double _seatWidth = 38;
  static const double _seatHeight = 38;
  static const double _seatHorizontalPadding = 3;
  static const double _aisleGap = 22;
  static const Set<String> _bookedSeats = <String>{
    '1A',
    '1D',
    '2F',
    '3B',
    '4C',
    '5E',
    '6A',
    '7D',
    '8F',
    '9C',
    '10B',
    '11E',
    '12D',
    '13A',
    '14F',
    '15C',
    '16B',
    '17E',
    '18D',
    '19A',
    '20F',
  };

  String? _selectedSeat;

  Map<String, dynamic> get _routeArgs {
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map<String, dynamic>) {
      return args;
    }
    return const <String, dynamic>{};
  }

  String _seatType(String seatId) {
    final col = seatId.substring(seatId.length - 1);
    if (col == 'A' || col == 'F') {
      return 'Window';
    }
    if (col == 'C' || col == 'D') {
      return 'Aisle';
    }
    return 'Middle';
  }

  int _seatPrice(String seatId) {
    final type = _seatType(seatId);
    if (type == 'Window') {
      return widget.windowSeatPrice;
    }
    if (type == 'Aisle') {
      return widget.aisleSeatPrice;
    }
    return widget.middleSeatPrice;
  }

  String _formatAmount(int amount) {
    const rupee = '\u20B9';
    final value = amount.toString();
    if (value.length <= 3) {
      return '$rupee$value';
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
    return '$rupee${parts.join(',')},$lastThree';
  }

  void _onSeatTap(String seatId) {
    if (_bookedSeats.contains(seatId)) {
      return;
    }

    setState(() {
      _selectedSeat = _selectedSeat == seatId ? null : seatId;
    });
  }

  void _onContinue() {
    if (_selectedSeat == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please select a seat to continue'),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(14),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    if (widget.mealSelectionBuilder != null) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: widget.mealSelectionBuilder!),
      );
      return;
    }

    Navigator.pushNamed(
      context,
      '/flight-meal-selection',
      arguments: <String, dynamic>{
        ..._routeArgs,
        'seat': _selectedSeat!,
        'selectedSeat': _selectedSeat!,
        'seatType': _seatType(_selectedSeat!),
        'seatPrice': _seatPrice(_selectedSeat!),
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedSeatText = _selectedSeat == null
        ? 'Selected Seat: Not selected'
        : 'Selected Seat: $_selectedSeat (${_seatType(_selectedSeat!)})';
    final seatPrice = _selectedSeat == null ? 0 : _seatPrice(_selectedSeat!);

    return Scaffold(
      backgroundColor: const Color(0xFFF2F8FF),
      appBar: AppBar(
        title: const Text('Select Seat'),
        backgroundColor: FlightBrandColors.primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      bottomNavigationBar: _buildBottomCta(seatPrice),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFDDEAF8)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.event_seat_rounded,
                      color: FlightBrandColors.primaryBlue,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        child: Text(
                          selectedSeatText,
                          key: ValueKey<String>(selectedSeatText),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  children: [
                    _buildSeatMapCard(),
                    const SizedBox(height: 12),
                    _buildLegendCard(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSeatMapCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDDEAF8)),
      ),
      child: Column(
        children: [
          _buildSeatHeaderRow(),
          const SizedBox(height: 10),
          for (int row = 1; row <= _totalRows; row++) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (int index = 0; index < _seatColumns.length; index++) ...[
                  if (index == 3) const SizedBox(width: _aisleGap),
                  _buildSeat(row, _seatColumns[index]),
                ],
              ],
            ),
            if (row != _totalRows) const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }

  Widget _buildSeatHeaderRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (int index = 0; index < _seatColumns.length; index++) ...[
          if (index == 3) const SizedBox(width: _aisleGap),
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: _seatHorizontalPadding),
            child: SizedBox(
              width: _seatWidth,
              child: Text(
                _seatColumns[index],
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF6A7B92),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSeat(int row, String column) {
    final seatId = '$row$column';
    final isBooked = _bookedSeats.contains(seatId);
    final isSelected = _selectedSeat == seatId;

    final Color fillColor;
    final Color borderColor;
    final Color textColor;

    if (isBooked) {
      fillColor = const Color(0xFFE9EDF4);
      borderColor = const Color(0xFFD7DEE8);
      textColor = const Color(0xFF97A5B7);
    } else if (isSelected) {
      fillColor = AppTheme.primaryColor;
      borderColor = const Color(0xFF1278CB);
      textColor = Colors.white;
    } else {
      fillColor = Colors.white;
      borderColor = const Color(0xFFC7DBF3);
      textColor = const Color(0xFF335170);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: _seatHorizontalPadding),
      child: GestureDetector(
        onTap: () => _onSeatTap(seatId),
        child: AnimatedScale(
          duration: const Duration(milliseconds: 180),
          scale: isSelected ? 1.08 : 1,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            width: _seatWidth,
            height: _seatHeight,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: fillColor,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: borderColor, width: 1.25),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: AppTheme.primaryColor.withValues(alpha: 0.22),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: Text(
              seatId,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: textColor,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLegendCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFDDEAF8)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _legendItem('Available', Colors.white, const Color(0xFFC7DBF3)),
          _legendItem(
            'Selected',
            AppTheme.primaryColor,
            const Color(0xFF1278CB),
          ),
          _legendItem(
            'Booked',
            const Color(0xFFE9EDF4),
            const Color(0xFFD7DEE8),
          ),
        ],
      ),
    );
  }

  Widget _legendItem(String label, Color fillColor, Color borderColor) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: fillColor,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: borderColor),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomCta(int seatPrice) {
    final canContinue = _selectedSeat != null;
    final priceLabel = canContinue
        ? '${_formatAmount(seatPrice)} / seat'
        : '${_formatAmount(widget.middleSeatPrice)} onwards';

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFDDEAF8))),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    priceLabel,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  Text(
                    canContinue
                        ? '${_seatType(_selectedSeat!)} seat fare'
                        : 'Choose one seat',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.blueGrey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: _onContinue,
                style: ElevatedButton.styleFrom(
                  backgroundColor: FlightBrandColors.primaryBlue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 26),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Continue',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
