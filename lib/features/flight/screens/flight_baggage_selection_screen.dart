import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class FlightBaggageSelectionScreen extends StatefulWidget {
  const FlightBaggageSelectionScreen({super.key});

  @override
  State<FlightBaggageSelectionScreen> createState() =>
      _FlightBaggageSelectionScreenState();
}

class _FlightBaggageSelectionScreenState
    extends State<FlightBaggageSelectionScreen> {
  static const List<_BaggageOption> _options = <_BaggageOption>[
    _BaggageOption(
      label: '15kg',
      description: 'Check-in baggage',
      price: 0,
      icon: Icons.luggage_rounded,
    ),
    _BaggageOption(
      label: '20kg',
      description: 'Check-in baggage',
      price: 300,
      icon: Icons.work_outline_rounded,
    ),
    _BaggageOption(
      label: '25kg',
      description: 'Check-in baggage',
      price: 600,
      icon: Icons.card_travel_rounded,
    ),
  ];

  int _selectedIndex = 0;

  _BaggageOption get _selected => _options[_selectedIndex];

  Map<String, dynamic> get _routeArgs {
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map<String, dynamic>) {
      return args;
    }
    return const <String, dynamic>{};
  }

  int get _mealPrice {
    final dynamic value = _routeArgs['mealPrice'];
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    if (value is String) {
      return int.tryParse(value) ?? 0;
    }
    return 0;
  }

  int get _seatPrice {
    final dynamic value = _routeArgs['seatPrice'] ?? _routeArgs['selectedSeatPrice'];
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    if (value is String) {
      return int.tryParse(value.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    }
    return 0;
  }

  String get _selectedSeat {
    final seat =
        (_routeArgs['selectedSeat'] ?? _routeArgs['seat'])?.toString().trim() ?? '';
    return seat.isEmpty ? 'Not selected' : seat;
  }

  String get _selectedMeal {
    final meal = _routeArgs['meal']?.toString().trim() ?? '';
    return meal.isEmpty ? 'Not selected' : meal;
  }

  String _formatAmount(int amount) => '\u20B9$amount';

  String _priceLabel(int price) {
    if (price == 0) {
      return 'Free';
    }
    return '+${_formatAmount(price)}';
  }

  void _onContinue() {
    final selectedBaggage = '${_selected.label} baggage';
    Navigator.pushNamed(
      context,
      '/flight-addons-summary',
      arguments: <String, dynamic>{
        ..._routeArgs,
        'seat': _selectedSeat,
        'selectedSeat': _selectedSeat,
        'seatPrice': _seatPrice,
        'meal': _selectedMeal,
        'baggage': selectedBaggage,
        'mealPrice': _mealPrice,
        'baggagePrice': _selected.price,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F8FF),
      appBar: AppBar(
        title: const Text('Select Baggage'),
        backgroundColor: FlightBrandColors.primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      bottomNavigationBar: _buildBottomCta(),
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
                      Icons.luggage_rounded,
                      color: FlightBrandColors.primaryBlue,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        child: Text(
                          'Selected: ${_selected.label} baggage',
                          key: ValueKey<String>(_selected.label),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                    ),
                    Text(
                      _selected.price == 0
                          ? 'Free'
                          : _formatAmount(_selected.price),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: _selected.price == 0
                            ? Colors.blueGrey.shade600
                            : AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                itemCount: _options.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final option = _options[index];
                  return _BaggageCard(
                    option: option,
                    selected: _selectedIndex == index,
                    priceLabel: _priceLabel(option.price),
                    onTap: () {
                      setState(() {
                        _selectedIndex = index;
                      });
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomCta() {
    final priceText = _selected.price == 0 ? 'Free' : _formatAmount(_selected.price);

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
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: Text(
                      priceText,
                      key: ValueKey<String>(priceText),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                  Text(
                    '${_selected.label} check-in baggage',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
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
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BaggageOption {
  final String label;
  final String description;
  final int price;
  final IconData icon;

  const _BaggageOption({
    required this.label,
    required this.description,
    required this.price,
    required this.icon,
  });
}

class _BaggageCard extends StatelessWidget {
  final _BaggageOption option;
  final bool selected;
  final String priceLabel;
  final VoidCallback onTap;

  const _BaggageCard({
    required this.option,
    required this.selected,
    required this.priceLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = selected ? AppTheme.primaryColor : const Color(0xFFDDEAF8);
    final fillColor = selected
        ? AppTheme.primaryColor.withValues(alpha: 0.06)
        : Colors.white;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: fillColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: selected ? 1.6 : 1),
          boxShadow: selected
              ? const [
                  BoxShadow(
                    color: Color(0x1A1A73E8),
                    blurRadius: 14,
                    offset: Offset(0, 8),
                  ),
                ]
              : const [
                  BoxShadow(
                    color: Color(0x0A000000),
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              height: 44,
              width: 44,
              decoration: BoxDecoration(
                color: selected
                    ? AppTheme.primaryColor.withValues(alpha: 0.12)
                    : const Color(0xFFF2F8FF),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                option.icon,
                color: selected ? AppTheme.primaryColor : Colors.blueGrey.shade700,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          option.label,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        child: selected
                            ? Container(
                                key: const ValueKey<String>('selected'),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryColor.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: const Text(
                                  'Selected',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.primaryColor,
                                  ),
                                ),
                              )
                            : const SizedBox(key: ValueKey<String>('unselected')),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    option.description,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.blueGrey.shade600,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    priceLabel,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: option.price == 0
                          ? Colors.blueGrey.shade700
                          : AppTheme.textPrimary,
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
}
