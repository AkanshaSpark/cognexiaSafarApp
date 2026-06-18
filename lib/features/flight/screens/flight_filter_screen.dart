// lib/screens/flight_filter_screen.dart

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class FlightFilterScreen extends StatefulWidget {
  final Map<String, dynamic>? initialFilters;
  final List<String> airlines;
  final double minPrice;
  final double maxPrice;

  const FlightFilterScreen({
    super.key,
    this.initialFilters,
    this.airlines = const <String>[
      'IndiGo',
      'Air India',
      'Vistara',
      'Akasa Air',
      'SpiceJet',
    ],
    this.minPrice = 2000,
    this.maxPrice = 30000,
  });

  @override
  State<FlightFilterScreen> createState() => _FlightFilterScreenState();
}

class _FlightFilterScreenState extends State<FlightFilterScreen> {
  // FIX: Consistent casing â€” matches _normalizeStops() in results screen
  static const List<String> _stopOptions = <String>[
    'Non-stop',
    '1 Stop',
    '1+ stops',
  ];
  static const List<String> _tabs = <String>[
    'Stops',
    'Time',
    'Airlines',
    'Price',
  ];
  static const List<Map<String, String>> _timeSlots = <Map<String, String>>[
    {'label': 'Morning', 'range': '6 am - 12 pm'},
    {'label': 'Afternoon', 'range': '12 pm - 6 pm'},
    {'label': 'Evening', 'range': 'After 6 pm'},
    {'label': 'Night', 'range': '12 am - 6 am'},
  ];

  late final double _effectiveMinPrice;
  late final double _effectiveMaxPrice;
  late RangeValues _selectedPriceRange;
  late final Set<String> _selectedStops;
  late final Set<String> _selectedDepartureSlots;
  late final Set<String> _selectedAirlines;
  bool _partiallyRefundableOnly = false;
  bool _freeMealsOnly = false;
  int _activeTab = 0;

  @override
  void initState() {
    super.initState();
    _effectiveMinPrice =
        widget.minPrice < widget.maxPrice ? widget.minPrice : 0;
    _effectiveMaxPrice =
        widget.maxPrice > widget.minPrice ? widget.maxPrice : 50000;

    _selectedStops = _readStringSet(widget.initialFilters?['stops']);
    _selectedDepartureSlots = _readStringSet(
      widget.initialFilters?['departureTime'],
    );
    _selectedAirlines = _readStringSet(widget.initialFilters?['airlines']);
    _selectedPriceRange = _resolveInitialPriceRange();
  }

  Set<String> _readStringSet(dynamic value) {
    if (value is! List) return <String>{};
    return value.whereType<String>().toSet();
  }

  RangeValues _resolveInitialPriceRange() {
    final raw = widget.initialFilters?['priceRange'];
    if (raw is! Map<String, dynamic>) {
      return RangeValues(_effectiveMinPrice, _effectiveMaxPrice);
    }
    final min = (raw['min'] as num?)?.toDouble() ?? _effectiveMinPrice;
    final max = (raw['max'] as num?)?.toDouble() ?? _effectiveMaxPrice;
    final safeMin =
        min.clamp(_effectiveMinPrice, _effectiveMaxPrice).toDouble();
    final safeMax =
        max.clamp(_effectiveMinPrice, _effectiveMaxPrice).toDouble();
    return RangeValues(
      safeMin <= safeMax ? safeMin : _effectiveMinPrice,
      safeMin <= safeMax ? safeMax : _effectiveMaxPrice,
    );
  }

  int get _previewResultCount => (widget.airlines.length * 20).clamp(12, 160);

  void _resetFilters() {
    setState(() {
      _selectedPriceRange = RangeValues(_effectiveMinPrice, _effectiveMaxPrice);
      _selectedStops.clear();
      _selectedDepartureSlots.clear();
      _selectedAirlines.clear();
      _partiallyRefundableOnly = false;
      _freeMealsOnly = false;
      _activeTab = 0;
    });
  }

  void _applyFilters() {
    final filtersData = <String, dynamic>{
      'priceRange': <String, int>{
        'min': _selectedPriceRange.start.round(),
        'max': _selectedPriceRange.end.round(),
      },
      'stops': _selectedStops.toList(),
      'departureTime': _selectedDepartureSlots.toList(),
      'airlines': _selectedAirlines.toList(),
    };
    Navigator.pop(context, filtersData);
  }

  String _formatCurrency(double value) {
    final text = value.round().toString();
    final buffer = StringBuffer();
    int counter = 0;
    for (int index = text.length - 1; index >= 0; index--) {
      buffer.write(text[index]);
      counter++;
      if (counter % 3 == 0 && index != 0) buffer.write(',');
    }
    return '\u20B9${buffer.toString().split('').reversed.join()}';
  }

  int get _priceDivisions {
    final distance = (_effectiveMaxPrice - _effectiveMinPrice).round();
    if (distance <= 0) return 1;
    return (distance / 20).round().clamp(1, 100);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F3F5),
      appBar: AppBar(
        title: const Text('Filters'),
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _resetFilters,
            child: const Text(
              'Reset',
              style: TextStyle(
                color: FlightBrandColors.primaryBlue,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 140),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTabs(),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFE3E3E7),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                'Showing $_previewResultCount results.',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: 18),
            if (_activeTab == 0) _buildStopsSection(),
            if (_activeTab == 1) _buildTimeSection(),
            if (_activeTab == 2) _buildAirlinesSection(),
            if (_activeTab == 3) _buildPricingSection(),
            const SizedBox(height: 16),
            _buildToggleRow(
              title: 'Partially Refundable Only',
              value: _partiallyRefundableOnly,
              onChanged: (v) => setState(() => _partiallyRefundableOnly = v),
            ),
            const SizedBox(height: 10),
            _buildToggleRow(
              title: 'Free Meals Only',
              value: _freeMealsOnly,
              onChanged: (v) => setState(() => _freeMealsOnly = v),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(16, 10, 16, 10 + bottomInset),
        decoration: const BoxDecoration(color: Colors.white),
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _applyFilters,
            style: ElevatedButton.styleFrom(
              elevation: 0,
              backgroundColor: FlightBrandColors.primaryBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Apply',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabs() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFDCDDDF)),
      ),
      child: Row(
        children: List.generate(_tabs.length, (index) {
          final selected = _activeTab == index;
          return Expanded(
            child: InkWell(
              onTap: () => setState(() => _activeTab = index),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _tabs[index],
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight:
                            selected ? FontWeight.w800 : FontWeight.w500,
                        color:
                            selected
                                ? FlightBrandColors.primaryBlue
                                : AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      width: 52,
                      height: 3,
                      decoration: BoxDecoration(
                        color:
                            selected
                                ? FlightBrandColors.primaryBlue
                                : Colors.transparent,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildStopsSection() {
    return _section(
      title: 'Stops',
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children:
            _stopOptions.map((stop) {
              final selected = _selectedStops.contains(stop);
              return FilterChip(
                selected: selected,
                label: Text(stop),
                showCheckmark: false,
                backgroundColor: Colors.white,
                selectedColor: FlightBrandColors.iconBackground,
                side: BorderSide(
                  color:
                      selected
                          ? const Color(0xFFBBDEFB)
                          : const Color(0xFFD5D7DB),
                ),
                labelStyle: TextStyle(
                  fontWeight: FontWeight.w700,
                  color:
                      selected ? FlightBrandColors.primaryBlue : AppTheme.textPrimary,
                ),
                onSelected: (_) {
                  setState(() {
                    if (selected) {
                      _selectedStops.remove(stop);
                    } else {
                      _selectedStops.add(stop);
                    }
                  });
                },
              );
            }).toList(),
      ),
    );
  }

  Widget _buildTimeSection() {
    return _section(
      title: 'Departure from Origin',
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children:
            _timeSlots.map((slot) {
              final label = slot['label']!;
              final selected = _selectedDepartureSlots.contains(label);
              return InkWell(
                onTap: () {
                  setState(() {
                    if (selected) {
                      _selectedDepartureSlots.remove(label);
                    } else {
                      _selectedDepartureSlots.add(label);
                    }
                  });
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 148,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color:
                        selected ? FlightBrandColors.iconBackground : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color:
                          selected
                              ? const Color(0xFFBBDEFB)
                              : const Color(0xFFD8DADE),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color:
                              selected
                                  ? FlightBrandColors.primaryBlue
                                  : AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        slot['range']!,
                        style: TextStyle(
                          color: Colors.blueGrey.shade700,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
      ),
    );
  }

  Widget _buildAirlinesSection() {
    return _section(
      title: 'Airlines',
      child: Column(
        children:
            widget.airlines.map((airline) {
              final selected = _selectedAirlines.contains(airline);
              return InkWell(
                onTap: () {
                  setState(() {
                    if (selected) {
                      _selectedAirlines.remove(airline);
                    } else {
                      _selectedAirlines.add(airline);
                    }
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color:
                              selected ? FlightBrandColors.primaryBlue : Colors.white,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: const Color(0xFFD4D6DA)),
                        ),
                        child:
                            selected
                                ? const Icon(
                                  Icons.check,
                                  size: 16,
                                  color: Colors.white,
                                )
                                : null,
                      ),
                      const SizedBox(width: 12),
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: FlightBrandColors.iconBackground,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          airline.isEmpty ? '?' : airline[0].toUpperCase(),
                          style: const TextStyle(
                            color: FlightBrandColors.primaryBlue,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          airline,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
      ),
    );
  }

  Widget _buildPricingSection() {
    return _section(
      title: 'Pricing',
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _priceTag(_formatCurrency(_selectedPriceRange.start)),
              _priceTag(_formatCurrency(_selectedPriceRange.end)),
            ],
          ),
          const SizedBox(height: 8),
          RangeSlider(
            values: _selectedPriceRange,
            min: _effectiveMinPrice,
            max: _effectiveMaxPrice,
            divisions: _priceDivisions,
            activeColor: FlightBrandColors.primaryBlue,
            inactiveColor: const Color(0xFFE2E2E5),
            labels: RangeLabels(
              _formatCurrency(_selectedPriceRange.start),
              _formatCurrency(_selectedPriceRange.end),
            ),
            onChanged: (value) => setState(() => _selectedPriceRange = value),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleRow({
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: AppTheme.textPrimary,
            ),
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: FlightBrandColors.primaryBlue,
          inactiveThumbColor: const Color(0xFFE4E4E6),
          inactiveTrackColor: const Color(0xFFCCCCCF),
        ),
      ],
    );
  }

  Widget _section({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: Color(0xFFE2E2E5)),
          bottom: BorderSide(color: Color(0xFFE2E2E5)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _priceTag(String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFE5E5E8),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        value,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 12,
          color: AppTheme.textPrimary,
        ),
      ),
    );
  }
}
