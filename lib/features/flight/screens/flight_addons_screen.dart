import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'flight_passenger_details_screen.dart';

class FlightAddonsScreen extends StatefulWidget {
  final String airline;
  final String flightCode;
  final String from;
  final String to;
  final String departTime;
  final String arriveTime;
  final String duration;
  final String date;
  final String travellerClass;
  final String baseAmount;
  final String selectedFare;
  final Map<String, String> flightDetails;

  const FlightAddonsScreen({
    super.key,
    required this.airline,
    required this.flightCode,
    required this.from,
    required this.to,
    required this.departTime,
    required this.arriveTime,
    required this.duration,
    required this.date,
    required this.travellerClass,
    required this.baseAmount,
    required this.selectedFare,
    required this.flightDetails,
  });

  @override
  State<FlightAddonsScreen> createState() => _FlightAddonsScreenState();
}

class _FlightAddonsScreenState extends State<FlightAddonsScreen> {
  static const List<Map<String, dynamic>> _mealOptions = [
    {'label': 'No Meal', 'price': 0, 'icon': Icons.do_not_disturb_alt_rounded},
    {'label': 'Veg Meal', 'price': 199, 'icon': Icons.eco_rounded},
    {
      'label': 'Non-Veg Meal',
      'price': 249,
      'icon': Icons.restaurant_menu_rounded,
    },
  ];

  static const List<Map<String, dynamic>> _baggageOptions = [
    {'label': '15kg', 'price': 0, 'subtitle': 'Base baggage'},
    {'label': '20kg', 'price': 300, 'subtitle': 'Recommended'},
    {'label': '25kg', 'price': 600, 'subtitle': 'Extra comfort'},
  ];

  static const List<String> _seatColumns = ['A', 'B', 'C', 'D', 'E', 'F'];
  static const Set<String> _bookedSeats = {
    '1C',
    '1F',
    '2A',
    '3D',
    '4B',
    '5E',
    '6C',
    '7A',
    '8F',
  };

  String? _selectedSeat;
  final Set<String> _pressedSeats = <String>{};
  String _selectedMealLabel = 'No Meal';
  int _selectedMealPrice = 0;
  String _selectedBaggageLabel = '15kg';
  int _selectedBaggagePrice = 0;

  int get _baseFare => _parseAmount(widget.baseAmount);
  int get _seatTotal =>
      _selectedSeat == null ? 0 : _seatPriceFor(_selectedSeat!);
  int get _addonsTotal =>
      _seatTotal + _selectedMealPrice + _selectedBaggagePrice;
  int get _finalTotal => _baseFare + _addonsTotal;

  int _parseAmount(String value) {
    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(digits) ?? 0;
  }

  String _seatTypeFor(String seatId) {
    final column = seatId.substring(seatId.length - 1);
    if (column == 'A' || column == 'F') {
      return 'Window';
    }
    if (column == 'C' || column == 'D') {
      return 'Aisle';
    }
    return 'Middle';
  }

  int _seatPriceFor(String seatId) {
    final type = _seatTypeFor(seatId);
    if (type == 'Window') {
      return 200;
    }
    if (type == 'Aisle') {
      return 150;
    }
    return 100;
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

  void _onContinue() {
    final addonsPayload = <String, String>{
      'seat': _selectedSeat ?? 'Not selected',
      'meal': _selectedMealLabel,
      'baggage': _selectedBaggageLabel,
      'addonsTotal': _formatAmount(_addonsTotal),
      'finalTotal': _formatAmount(_finalTotal),
      ...widget.flightDetails,
    };

    Navigator.push(
      context,
      MaterialPageRoute(
        settings: RouteSettings(arguments: addonsPayload),
        builder:
            (_) => PassengerDetailsScreen(
              airline: widget.airline,
              flightCode: widget.flightCode,
              from: widget.from,
              to: widget.to,
              departTime: widget.departTime,
              arriveTime: widget.arriveTime,
              duration: widget.duration,
              date: widget.date,
              totalAmount: _formatAmount(_finalTotal),
              bookingType: 'flight',
              travellerClass: widget.travellerClass,
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F7FC),
      appBar: AppBar(
        title: const Text('Flight Add-ons'),
        backgroundColor: FlightBrandColors.primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      bottomNavigationBar: _buildBottomBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(0, 0, 0, 16),
        child: Column(
          children: [
            _buildTopSummaryStrip(),
            const SizedBox(height: 10),
            _buildSelectedSummaryStrip(),
            const SizedBox(height: 14),
            _buildSeatSelectionSection(),
            const SizedBox(height: 14),
            _buildMealSelectionSection(),
            const SizedBox(height: 14),
            _buildBaggageSelectionSection(),
            const SizedBox(height: 14),
            _buildOfferSection(),
            const SizedBox(height: 14),
            _buildPriceSummarySection(),
          ],
        ),
      ),
    );
  }

  String get _mealSummaryLabel {
    if (_selectedMealLabel == 'Veg Meal') {
      return 'Veg';
    }
    if (_selectedMealLabel == 'Non-Veg Meal') {
      return 'Non-Veg';
    }
    return 'No Meal';
  }

  Widget _buildSelectedSummaryStrip() {
    final parts = <String>[
      if (_selectedSeat != null) 'Seat: $_selectedSeat',
      'Meal: $_mealSummaryLabel',
      'Baggage: $_selectedBaggageLabel',
    ];
    final summaryText = parts.join(' | ');

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primaryColor.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.fact_check_rounded,
            size: 16,
            color: AppTheme.primaryColor.withValues(alpha: 0.9),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: Text(
                summaryText,
                key: ValueKey<String>(summaryText),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopSummaryStrip() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            FlightBrandColors.primaryBlue,
            Color.alphaBlend(
              Colors.black.withValues(alpha: 0.14),
              FlightBrandColors.primaryBlue,
            ),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: FlightBrandColors.primaryBlue.withValues(alpha: 0.2),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.flight_takeoff_rounded,
                color: Colors.white,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${widget.from} \u2192 ${widget.to}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                widget.date,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _summaryChip(
                  title: '${widget.airline} ${widget.flightCode}',
                  icon: Icons.airline_seat_recline_normal_rounded,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _summaryChip(
                  title: '${widget.selectedFare} Fare',
                  icon: Icons.workspace_premium_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryChip({required String title, required IconData icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 14),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSeatSelectionSection() {
    return _sectionCard(
      title: '1. Seat Selection',
      icon: Icons.event_seat_rounded,
      subtitle: 'Choose your preferred seat (3-3 layout)',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Text(
              _selectedSeat == null
                  ? 'Selected Seat: Not selected'
                  : 'Selected Seat: $_selectedSeat',
              key: ValueKey<String?>(_selectedSeat),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppTheme.primaryColor,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FBFF),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFDCE7F6)),
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      const SizedBox(width: 26),
                      ...List.generate(_seatColumns.length, (index) {
                        final gap = index == 3;
                        return Padding(
                          padding: EdgeInsets.only(
                            left: gap ? 12 : 4,
                            right: 4,
                          ),
                          child: SizedBox(
                            width: 34,
                            child: Text(
                              _seatColumns[index],
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Colors.blueGrey.shade600,
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                ...List.generate(8, (rowIndex) {
                  final row = rowIndex + 1;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 20,
                          child: Text(
                            '$row',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.blueGrey.shade600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        ...List.generate(_seatColumns.length, (colIndex) {
                          final gap = colIndex == 3;
                          final seatId = '$row${_seatColumns[colIndex]}';
                          final isBooked = _bookedSeats.contains(seatId);
                          final isSelected = _selectedSeat == seatId;

                          return Padding(
                            padding: EdgeInsets.only(
                              left: gap ? 12 : 4,
                              right: 4,
                            ),
                            child: InkWell(
                              onHighlightChanged:
                                  isBooked
                                      ? null
                                      : (isPressed) {
                                        setState(() {
                                          if (isPressed) {
                                            _pressedSeats.add(seatId);
                                          } else {
                                            _pressedSeats.remove(seatId);
                                          }
                                        });
                                      },
                              onTap:
                                  isBooked
                                      ? null
                                      : () {
                                        setState(() {
                                          _selectedSeat =
                                              isSelected ? null : seatId;
                                          _pressedSeats.remove(seatId);
                                        });
                                      },
                              onTapCancel: () {
                                if (_pressedSeats.contains(seatId)) {
                                  setState(() {
                                    _pressedSeats.remove(seatId);
                                  });
                                }
                              },
                              borderRadius: BorderRadius.circular(8),
                              child: AnimatedScale(
                                scale:
                                    _pressedSeats.contains(seatId) ? 0.9 : 1.0,
                                duration: const Duration(milliseconds: 240),
                                curve: Curves.easeOutCubic,
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 220),
                                  curve: Curves.easeOutCubic,
                                  width: 34,
                                  height: 30,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color:
                                        isBooked
                                            ? const Color(0xFFE0E0E0)
                                            : isSelected
                                            ? AppTheme.primaryColor
                                            : Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color:
                                          isBooked
                                              ? const Color(0xFFBDBDBD)
                                              : isSelected
                                              ? AppTheme.primaryColor
                                              : const Color(0xFFCFE0F4),
                                    ),
                                    boxShadow:
                                        isSelected
                                            ? [
                                              BoxShadow(
                                                color: AppTheme.primaryColor
                                                    .withValues(alpha: 0.28),
                                                blurRadius: 10,
                                                spreadRadius: 0.4,
                                                offset: const Offset(0, 4),
                                              ),
                                            ]
                                            : null,
                                  ),
                                  child: Text(
                                    seatId,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color:
                                          isBooked
                                              ? const Color(0xFF616161)
                                              : isSelected
                                              ? Colors.white
                                              : const Color(0xFF455A64),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _LegendChip(
                label: 'Available',
                color: Colors.white,
                border: Color(0xFFCFE0F4),
                textColor: Color(0xFF455A64),
              ),
              _LegendChip(
                label: 'Selected',
                color: AppTheme.primaryColor,
                border: AppTheme.primaryColor,
                textColor: Colors.white,
              ),
              _LegendChip(
                label: 'Booked',
                color: Color(0xFFE0E0E0),
                border: Color(0xFFBDBDBD),
                textColor: Color(0xFF616161),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMealSelectionSection() {
    return _sectionCard(
      title: '2. Meal Selection',
      icon: Icons.restaurant_rounded,
      subtitle: 'Pre-book your meal for better price',
      child: Column(
        children:
            _mealOptions.map((option) {
              final label = option['label'] as String;
              final price = option['price'] as int;
              final icon = option['icon'] as IconData;
              final selected = _selectedMealLabel == label;

              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InkWell(
                  onTap: () {
                    setState(() {
                      _selectedMealLabel = label;
                      _selectedMealPrice = price;
                    });
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color:
                          selected
                              ? AppTheme.primaryColor.withValues(alpha: 0.08)
                              : const Color(0xFFF8FBFF),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color:
                            selected
                                ? AppTheme.primaryColor
                                : const Color(0xFFDCE7F6),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          icon,
                          color:
                              selected
                                  ? AppTheme.primaryColor
                                  : Colors.blueGrey.shade400,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            label,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ),
                        Text(
                          price == 0 ? 'Included' : '+${_formatAmount(price)}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color:
                                price == 0
                                    ? Colors.green.shade700
                                    : AppTheme.primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
      ),
    );
  }

  Widget _buildBaggageSelectionSection() {
    return _sectionCard(
      title: '3. Baggage Selection',
      icon: Icons.luggage_rounded,
      subtitle: 'Select check-in baggage allowance',
      child: Column(
        children:
            _baggageOptions.map((option) {
              final label = option['label'] as String;
              final price = option['price'] as int;
              final subtitle = option['subtitle'] as String;
              final selected = _selectedBaggageLabel == label;

              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InkWell(
                  onTap: () {
                    setState(() {
                      _selectedBaggageLabel = label;
                      _selectedBaggagePrice = price;
                    });
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color:
                          selected
                              ? AppTheme.primaryColor.withValues(alpha: 0.1)
                              : const Color(0xFFF8FBFF),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color:
                            selected
                                ? AppTheme.primaryColor
                                : const Color(0xFFDCE7F6),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          selected
                              ? Icons.radio_button_checked_rounded
                              : Icons.radio_button_off_rounded,
                          color:
                              selected
                                  ? AppTheme.primaryColor
                                  : Colors.blueGrey.shade400,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                label,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                subtitle,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.blueGrey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          price == 0 ? 'Free' : '+${_formatAmount(price)}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color:
                                price == 0
                                    ? Colors.green.shade700
                                    : AppTheme.primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
      ),
    );
  }

  Widget _buildOfferSection() {
    return _sectionCard(
      title: 'Offers',
      icon: Icons.local_offer_rounded,
      subtitle: 'Smart suggestions for this trip',
      child: Column(
        children: [
          _offerTile(
            title: 'Add meal @ \u20B9199',
            subtitle: 'Pre-book now and avoid higher onboard prices.',
          ),
          const SizedBox(height: 8),
          _offerTile(
            title: 'Extra baggage discount',
            subtitle: 'Save more when you add baggage in advance.',
          ),
        ],
      ),
    );
  }

  Widget _offerTile({required String title, required String subtitle}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFE3F2FD), Color(0xFFFFFFFF)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD8E7FA)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.bolt_rounded,
            color: FlightBrandColors.primaryBlue,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: FlightBrandColors.primaryBlue,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: Colors.blueGrey.shade700,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceSummarySection() {
    return _sectionCard(
      title: 'Price Summary',
      icon: Icons.receipt_long_rounded,
      subtitle: 'Transparent fare breakdown',
      child: Column(
        children: [
          _summaryRow('Base Fare', _formatAmount(_baseFare)),
          const SizedBox(height: 6),
          _summaryRow(
            'Add-ons Total',
            _formatAmount(_addonsTotal),
            emphasize: true,
          ),
          const SizedBox(height: 8),
          Divider(color: Colors.grey.shade200),
          const SizedBox(height: 8),
          _summaryRow('Final Total', _formatAmount(_finalTotal), primary: true),
        ],
      ),
    );
  }

  Widget _summaryRow(
    String label,
    String value, {
    bool emphasize = false,
    bool primary = false,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: emphasize ? 14 : 13,
              fontWeight: emphasize ? FontWeight.w700 : FontWeight.w600,
              color: Colors.blueGrey.shade700,
            ),
          ),
        ),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          transitionBuilder:
              (child, animation) =>
                  FadeTransition(opacity: animation, child: child),
          child: Text(
            value,
            key: ValueKey<String>(value + label),
            style: TextStyle(
              fontSize: primary ? 18 : 14,
              fontWeight: FontWeight.w800,
              color: primary ? AppTheme.primaryColor : AppTheme.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.09),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Total Price',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Text(
                      _formatAmount(_finalTotal),
                      key: ValueKey<int>(_finalTotal),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: FlightBrandColors.primaryBlue,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Includes selected add-ons',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.blueGrey.shade500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton(
                onPressed: _onContinue,
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  backgroundColor: FlightBrandColors.primaryBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  'Continue ${_formatAmount(_finalTotal)} (incl. add-ons)',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    required IconData icon,
    required String subtitle,
    required Widget child,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: FlightBrandColors.iconBackground,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: FlightBrandColors.primaryBlue, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.blueGrey.shade600,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _LegendChip extends StatelessWidget {
  final String label;
  final Color color;
  final Color border;
  final Color textColor;

  const _LegendChip({
    required this.label,
    required this.color,
    required this.border,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }
}
