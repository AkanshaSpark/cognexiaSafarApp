//lib/screens/flights_screen.dart
import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'flight_results_screen.dart';
import 'flight_search_models.dart';

class FlightsScreen extends StatelessWidget {
  const FlightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const FlightSearchScreen();
  }
}

class FlightSearchScreen extends StatefulWidget {
  const FlightSearchScreen({super.key});

  @override
  State<FlightSearchScreen> createState() => _FlightSearchScreenState();
}

class _FlightSearchScreenState extends State<FlightSearchScreen> {
  static const Color _primaryBlue = Color(0xFF1565C0);
  static const Color _flightBlue = Color(0xFF1E88E5);
  static const Color _screenBackground = Color(0xFFE3F2FD);
  static const Color _inputTextColor = Color(0xFF212121);
  static const double _swapButtonSize = 32;

  static const List<_PromoSlideData> _promoSlides = [
    _PromoSlideData(
      gradient: [Colors.black, Colors.black],
      title: 'SPECIAL OFFER',
      heading: 'Best Flight Fares',
      subtitle: 'Book early and save more',
      imageUrl:
          'https://images.unsplash.com/photo-1436491865332-7a61a109cc05?w=600',
    ),
    _PromoSlideData(
      gradient: [Colors.black, Colors.black],
      title: 'ZERO CANCELLATION',
      heading: 'Fly Without Worry',
      subtitle: 'Free cancellation on select flights',
      imageUrl:
          'https://images.unsplash.com/photo-1542296332-2e4473faf563?w=600',
    ),
    _PromoSlideData(
      gradient: [Colors.black, Colors.black],
      title: 'EXCLUSIVE DEAL',
      heading: 'Upto 25% OFF',
      subtitle: 'On domestic flight bookings',
      imageUrl:
          'https://images.unsplash.com/photo-1464037866556-6812c9d1c72e?w=600',
    ),
  ];

  final PageController _promoPageController =
      PageController(viewportFraction: 0.92);
  Timer? _promoTimer;
  int _activePromoIndex = 0;
  final Map<String, bool> _isTapped = {};
  final List<bool> _isTripTabTapped = [false, false, false];

  FlightTripType _tripType = FlightTripType.oneWay;
  TravellerInfo _travellerInfo = const TravellerInfo(
    adults: 1,
    children: 0,
    infants: 0,
    cabinLabel: 'Economy',
    cabinClass: 1,
  );

  final TextEditingController _fromController = TextEditingController(
    text: 'New Delhi',
  );
  final TextEditingController _toController = TextEditingController(
    text: 'Mumbai',
  );
  final TextEditingController _departureDateController = TextEditingController(
    text: '15 Apr 2026',
  );
  final TextEditingController _returnDateController = TextEditingController(
    text: '22 Apr 2026',
  );
  final List<TextEditingController> _multiFromControllers =
      <TextEditingController>[
    TextEditingController(text: 'New Delhi'),
    TextEditingController(text: 'Mumbai'),
  ];
  final List<TextEditingController> _multiToControllers =
      <TextEditingController>[
    TextEditingController(text: 'Mumbai'),
    TextEditingController(text: 'Bengaluru'),
  ];
  final List<TextEditingController> _multiDateControllers =
      <TextEditingController>[
    TextEditingController(text: '15 Apr 2026'),
    TextEditingController(text: '20 Apr 2026'),
  ];

  @override
  void initState() {
    super.initState();
    _promoTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!_promoPageController.hasClients) {
        return;
      }
      final nextPage = (_activePromoIndex + 1) % _promoSlides.length;
      _promoPageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _promoTimer?.cancel();
    _promoPageController.dispose();
    _fromController.dispose();
    _toController.dispose();
    _departureDateController.dispose();
    _returnDateController.dispose();
    for (final controller in _multiFromControllers) {
      controller.dispose();
    }
    for (final controller in _multiToControllers) {
      controller.dispose();
    }
    for (final controller in _multiDateControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _swapLocations() {
    final temp = _fromController.text;
    _fromController.text = _toController.text;
    _toController.text = temp;
    setState(() {});
  }

  Future<void> _pickDate(
    TextEditingController controller, {
    DateTime? firstDate,
    DateTime? initialDate,
  }) async {
    final now = DateTime.now();
    final parsedInitial = _tryParseDisplayDate(controller.text) ??
        initialDate ??
        now.add(const Duration(days: 5));
    final picked = await showDatePicker(
      context: context,
      initialDate: parsedInitial.isBefore(now) ? now : parsedInitial,
      firstDate: firstDate ?? now,
      lastDate: now.add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.primaryColor,
              onPrimary: Colors.white,
              surface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked == null) {
      return;
    }
    controller.text = _formatDisplayDate(picked);
    setState(() {});
  }

  DateTime? _tryParseDisplayDate(String value) {
    final parts = value.split(' ');
    if (parts.length != 3) {
      return null;
    }
    const monthMap = <String, int>{
      'Jan': 1,
      'Feb': 2,
      'Mar': 3,
      'Apr': 4,
      'May': 5,
      'Jun': 6,
      'Jul': 7,
      'Aug': 8,
      'Sep': 9,
      'Oct': 10,
      'Nov': 11,
      'Dec': 12,
    };
    final day = int.tryParse(parts[0]);
    final month = monthMap[parts[1]];
    final year = int.tryParse(parts[2]);
    if (day == null || month == null || year == null) {
      return null;
    }
    return DateTime(year, month, day);
  }

  String _formatDisplayDate(DateTime date) {
    const months = <String>[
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
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  void _selectTripType(FlightTripType value) {
    setState(() {
      _tripType = value;
      for (var index = 0; index < _isTripTabTapped.length; index++) {
        _isTripTabTapped[index] = false;
      }
    });
  }

  void _goToResults() {
    if (_tripType == FlightTripType.multiCity) {
      final from = _multiFromControllers.first.text.trim();
      final to = _multiToControllers.first.text.trim();
      if (from.isEmpty || to.isEmpty) {
        _showSnack('Please enter origin and destination for first segment');
        return;
      }
    } else if (_fromController.text.trim().isEmpty ||
        _toController.text.trim().isEmpty) {
      _showSnack('Please enter departure and destination');
      return;
    }
    if (_tripType == FlightTripType.roundTrip &&
        _returnDateController.text.trim().isEmpty) {
      _showSnack('Please enter return date');
      return;
    }

    FocusScope.of(context).unfocus();
    final params = FlightSearchParams(
      tripType: _tripType,
      selectedFilter: 'Regular',
      travellerInfo: _travellerInfo,
      from: _fromController.text.trim(),
      to: _toController.text.trim(),
      departureDate: _departureDateController.text.trim(),
      returnDate: _returnDateController.text.trim(),
      multiFrom: _multiFromControllers.map((c) => c.text.trim()).toList(),
      multiTo: _multiToControllers.map((c) => c.text.trim()).toList(),
      multiDate: _multiDateControllers.map((c) => c.text.trim()).toList(),
    );
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FlightResultsScreen(searchParams: params),
      ),
    );
  }

  void _showTravellerSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        TravellerInfo temp = _travellerInfo;
        return StatefulBuilder(
          builder: (context, setSheetState) {
            Widget countTile({
              required String label,
              required String subLabel,
              required int count,
              required VoidCallback onMinus,
              required VoidCallback onAdd,
              bool canDecrement = true,
            }) {
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7FAFF),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFD9E4F2)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            label,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subLabel,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.blueGrey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: const Color(0xFFD3DFEE)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _counterButton(
                            icon: Icons.remove,
                            onTap: canDecrement ? onMinus : null,
                          ),
                          SizedBox(
                            width: 36,
                            child: Text(
                              '$count',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          _counterButton(icon: Icons.add, onTap: onAdd),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }

            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: Container(
                              height: 4,
                              width: 42,
                              decoration: BoxDecoration(
                                color: const Color(0xFFD7DFEA),
                                borderRadius: BorderRadius.circular(100),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'Travellers & Cabin Class',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 14),
                          countTile(
                            label: 'Adults',
                            subLabel: '12+ years',
                            count: temp.adults,
                            canDecrement: temp.adults > 1,
                            onMinus: () => setSheetState(() {
                              if (temp.adults > 1) {
                                temp = temp.copyWith(adults: temp.adults - 1);
                              }
                            }),
                            onAdd: () => setSheetState(
                              () =>
                                  temp = temp.copyWith(adults: temp.adults + 1),
                            ),
                          ),
                          countTile(
                            label: 'Children',
                            subLabel: '2 to 11 years',
                            count: temp.children,
                            canDecrement: temp.children > 0,
                            onMinus: () => setSheetState(() {
                              if (temp.children > 0) {
                                temp =
                                    temp.copyWith(children: temp.children - 1);
                              }
                            }),
                            onAdd: () => setSheetState(
                              () => temp = temp.copyWith(
                                children: temp.children + 1,
                              ),
                            ),
                          ),
                          countTile(
                            label: 'Infants',
                            subLabel: 'Under 2 years',
                            count: temp.infants,
                            canDecrement: temp.infants > 0,
                            onMinus: () => setSheetState(() {
                              if (temp.infants > 0) {
                                temp = temp.copyWith(infants: temp.infants - 1);
                              }
                            }),
                            onAdd: () => setSheetState(
                              () => temp =
                                  temp.copyWith(infants: temp.infants + 1),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Cabin Class',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Colors.blueGrey.shade700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Divider(
                            height: 1,
                            thickness: 1,
                            color: const Color(0xFFE3EBF5),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _sheetClassChip(
                                label: 'Economy',
                                classValue: 1,
                                selectedValue: temp.cabinClass,
                                onSelected: () => setSheetState(
                                  () => temp = temp.copyWith(
                                    cabinLabel: 'Economy',
                                    cabinClass: 1,
                                  ),
                                ),
                              ),
                              _sheetClassChip(
                                label: 'Premium Economy',
                                classValue: 2,
                                selectedValue: temp.cabinClass,
                                onSelected: () => setSheetState(
                                  () => temp = temp.copyWith(
                                    cabinLabel: 'Premium Economy',
                                    cabinClass: 2,
                                  ),
                                ),
                              ),
                              _sheetClassChip(
                                label: 'Business',
                                classValue: 3,
                                selectedValue: temp.cabinClass,
                                onSelected: () => setSheetState(
                                  () => temp = temp.copyWith(
                                    cabinLabel: 'Business',
                                    cabinClass: 3,
                                  ),
                                ),
                              ),
                              _sheetClassChip(
                                label: 'First Class',
                                classValue: 4,
                                selectedValue: temp.cabinClass,
                                onSelected: () => setSheetState(
                                  () => temp = temp.copyWith(
                                    cabinLabel: 'First Class',
                                    cabinClass: 4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: const BorderRadius.vertical(
                          bottom: Radius.circular(26),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 16,
                            offset: const Offset(0, -3),
                          ),
                        ],
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            elevation: 2,
                            backgroundColor: _flightBlue,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () {
                            setState(() => _travellerInfo = temp);
                            Navigator.pop(context);
                          },
                          child: const Text(
                            'Apply',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _sheetClassChip({
    required String label,
    required int classValue,
    required int selectedValue,
    required VoidCallback onSelected,
  }) {
    final bool selected = selectedValue == classValue;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onSelected,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            color: selected ? _flightBlue : Colors.white,
            border: Border.all(
              color: selected ? _flightBlue : const Color(0xFFD9E4F2),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : AppTheme.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }

  Widget _counterButton({required IconData icon, VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: const Color(0xFFD0DEEF)),
          color: onTap == null ? const Color(0xFFF1F3F6) : Colors.white,
        ),
        child: Icon(
          icon,
          size: 18,
          color: onTap == null
              ? Colors.blueGrey.shade300
              : Colors.blueGrey.shade800,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _screenBackground,
      appBar: AppBar(
        title: const Text(
          'Flights',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black),
        elevation: 0.5,
        shadowColor: Colors.black26,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(
            height: 1,
            thickness: 1,
            color: Color(0xFFE0E0E0),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildTripTabs(),
            _buildSearchCard(),
            _buildSearchButton(),
            LayoutBuilder(
              builder: (context, constraints) {
                return _buildSpecialOfferCarousel(constraints.maxWidth);
              },
            ),
            _sectionTitle('Popular Routes'),
            _buildPopularRoutes(),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          if (_tripType != FlightTripType.multiCity) _buildStandardSearchForm(),
          if (_tripType == FlightTripType.multiCity) _buildMultiCityForm(),
          const SizedBox(height: 12),
          _travellerField(),
        ],
      ),
    );
  }

  Widget _buildStandardSearchForm() {
    return Column(
      children: [
        _fromToCard(),
        const SizedBox(height: 12),
        _dateFields(),
      ],
    );
  }

  Widget _fromToCard() {
    return Container(
      decoration: _fieldDecoration(
        _isTapped['from'] == true ? 'from' : 'to',
        forceIdle: _isTapped['from'] != true && _isTapped['to'] != true,
      ),
      child: Stack(
        children: [
          Column(
            children: [
              _locationField(
                label: 'FROM',
                controller: _fromController,
                icon: Icons.flight_takeoff,
                tapKey: 'from',
              ),
              const Divider(height: 1, thickness: 1, color: Color(0xFFE0E0E0)),
              _locationField(
                label: 'TO',
                controller: _toController,
                icon: Icons.flight_land,
                tapKey: 'to',
              ),
            ],
          ),
          Positioned(
            right: 16,
            top: 0,
            bottom: 0,
            child: Center(child: _mainSwapButton()),
          ),
        ],
      ),
    );
  }

  Widget _locationField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required String tapKey,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _setTapped(tapKey, true),
      onTapUp: (_) => _setTapped(tapKey, false),
      onTapCancel: () => _setTapped(tapKey, false),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 62, 14),
        child: Row(
          children: [
            Icon(icon, color: _flightBlue, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: _flightBlue,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 3),
                  TextFormField(
                    controller: controller,
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    decoration: const InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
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

  Widget _mainSwapButton() {
    const tapKey = 'swap';
    return GestureDetector(
      onTapDown: (_) => _setTapped(tapKey, true),
      onTapUp: (_) => _setTapped(tapKey, false),
      onTapCancel: () => _setTapped(tapKey, false),
      onTap: _swapLocations,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color:
                _isTapped[tapKey] == true ? _flightBlue : Colors.grey.shade300,
            width: _isTapped[tapKey] == true ? 1.5 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.08),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: const SizedBox(
          width: _swapButtonSize,
          height: _swapButtonSize,
          child: Icon(
            Icons.swap_vert,
            color: _flightBlue,
            size: 20,
          ),
        ),
      ),
    );
  }

  Widget _dateFields() {
    final isRoundTrip = _tripType == FlightTripType.roundTrip;
    return Container(
      decoration: _fieldDecoration(
        _isTapped['date_departure'] == true ? 'date_departure' : 'date_return',
        forceIdle: _isTapped['date_departure'] != true &&
            _isTapped['date_return'] != true,
      ),
      child: isRoundTrip
          ? Row(
              children: [
                Expanded(
                  child: _dateField(
                    label: 'DEPARTURE',
                    controller: _departureDateController,
                  ),
                ),
                Container(
                  width: 1,
                  height: 42,
                  color: const Color(0xFFE0E0E0),
                ),
                Expanded(
                  child: _dateField(
                    label: 'RETURN',
                    controller: _returnDateController,
                  ),
                ),
              ],
            )
          : _dateField(
              label: 'DEPARTURE',
              controller: _departureDateController,
            ),
    );
  }

  Widget _dateField({
    required String label,
    required TextEditingController controller,
  }) {
    final tapKey = 'date_${label.toLowerCase()}';
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _setTapped(tapKey, true),
      onTapUp: (_) => _setTapped(tapKey, false),
      onTapCancel: () => _setTapped(tapKey, false),
      onTap: () => _pickDate(controller),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            const Icon(Icons.calendar_today, color: _flightBlue, size: 18),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: _flightBlue,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    controller.text,
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _setTapped(String key, bool value) {
    setState(() => _isTapped[key] = value);
  }

  BoxDecoration _fieldDecoration(String key, {bool forceIdle = false}) {
    final isTapped = !forceIdle && _isTapped[key] == true;
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: isTapped ? _flightBlue : Colors.grey.shade300,
        width: isTapped ? 1.5 : 1.0,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.grey.withValues(alpha: 0.08),
          blurRadius: 4,
          offset: const Offset(0, 2),
        ),
      ],
    );
  }

  Widget _buildSearchButton() {
    return Container(
      height: 52,
      margin: EdgeInsets.fromLTRB(
        16,
        _tripType == FlightTripType.multiCity ? 10 : 16,
        16,
        16,
      ),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: _goToResults,
          style: ElevatedButton.styleFrom(
            elevation: 0,
            backgroundColor: _flightBlue,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text(
            'Search Flights',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ),
      ),
    );
  }

  Widget _buildTripTabs() {
    const tabs = <({String title, FlightTripType type})>[
      (title: 'One Way', type: FlightTripType.oneWay),
      (title: 'Round Trip', type: FlightTripType.roundTrip),
      (title: 'Multi City', type: FlightTripType.multiCity),
    ];

    return Container(
      height: 44,
      margin: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: _screenBackground.withValues(alpha: 0.9),
          width: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: _flightBlue.withValues(alpha: 0.025),
            blurRadius: 6,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Row(
          children: List.generate(tabs.length, (index) {
            final tab = tabs[index];
            return Expanded(
              child: _tripTab(
                index: index,
                title: tab.title,
                isSelected: _tripType == tab.type,
                onTap: () => _selectTripType(tab.type),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _tripTab({
    required int index,
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final isTapped = _isTripTabTapped[index];
    final isActive = isSelected || isTapped;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) {
        setState(() => _isTripTabTapped[index] = true);
      },
      onTapUp: (_) => setState(() => _isTripTabTapped[index] = false),
      onTapCancel: () => setState(() => _isTripTabTapped[index] = false),
      onTap: onTap,
      child: AnimatedContainer(
        height: double.infinity,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isActive
                ? _flightBlue.withValues(alpha: 0.9)
                : Colors.transparent,
            width: 1.3,
          ),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: _flightBlue,
            fontSize: 11,
            fontWeight: isActive ? FontWeight.w800 : FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _buildMultiCityForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Route & Date',
          style: TextStyle(
            color: _inputTextColor,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 9),
        ...List.generate(_multiFromControllers.length, (index) {
          return _buildMultiSegment(index);
        }),
        const SizedBox(height: 3),
        if (_multiFromControllers.length < 4)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () {
                setState(() {
                  _multiFromControllers.add(TextEditingController(text: ''));
                  _multiToControllers.add(TextEditingController(text: ''));
                  _multiDateControllers.add(
                    TextEditingController(text: _departureDateController.text),
                  );
                });
              },
              icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
              label: const Text(
                'Add Another Flight',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
              ),
              style: TextButton.styleFrom(
                foregroundColor: _flightBlue,
                minimumSize: const Size(0, 36),
                padding: const EdgeInsets.symmetric(horizontal: 6),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                splashFactory: NoSplash.splashFactory,
                overlayColor: Colors.transparent,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildMultiSegment(int index) {
    final from = _multiFromControllers[index];
    final to = _multiToControllers[index];
    final date = _multiDateControllers[index];
    final showRemove = _multiFromControllers.length > 2;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(11, 9, 11, 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD5E8F8)),
        color: Colors.white,
        boxShadow: const [
          BoxShadow(
            color: Color(0x101565C0),
            blurRadius: 12,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 3,
                      height: 14,
                      decoration: BoxDecoration(
                        color: _flightBlue.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Flight ${index + 1}',
                      style: const TextStyle(
                        color: _flightBlue,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              if (showRemove)
                InkWell(
                  onTap: () {
                    setState(() {
                      _multiFromControllers.removeAt(index).dispose();
                      _multiToControllers.removeAt(index).dispose();
                      _multiDateControllers.removeAt(index).dispose();
                    });
                  },
                  child: Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.close,
                      color: Colors.red.shade500,
                      size: 16,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          _multiRoutePanel(from: from, to: to),
          const SizedBox(height: 8),
          _multiDateRow(controller: date),
        ],
      ),
    );
  }

  Widget _multiRoutePanel({
    required TextEditingController from,
    required TextEditingController to,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFBFDFF),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE1EAF3)),
      ),
      child: Column(
        children: [
          _multiLocationRow(
            label: 'From',
            controller: from,
            hint: 'Origin city',
            icon: Icons.flight_takeoff_rounded,
          ),
          const Padding(
            padding: EdgeInsets.only(left: 42, right: 10),
            child: Divider(height: 1, color: Color(0xFFE8EEF5)),
          ),
          _multiLocationRow(
            label: 'To',
            controller: to,
            hint: 'Destination city',
            icon: Icons.flight_land_rounded,
          ),
        ],
      ),
    );
  }

  Widget _multiLocationRow({
    required String label,
    required TextEditingController controller,
    required String hint,
    required IconData icon,
  }) {
    return SizedBox(
      height: 44,
      child: Row(
        children: [
          const SizedBox(width: 9),
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: _screenBackground.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 15, color: _flightBlue),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label.toUpperCase(),
                  style: const TextStyle(
                    color: _flightBlue,
                    fontWeight: FontWeight.w800,
                    fontSize: 9,
                  ),
                ),
                const SizedBox(height: 1),
                TextFormField(
                  controller: controller,
                  style: const TextStyle(
                    color: _inputTextColor,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                  decoration: InputDecoration(
                    hintText: hint,
                    isDense: true,
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
        ],
      ),
    );
  }

  Widget _multiDateRow({required TextEditingController controller}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _pickDate(controller),
      child: Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 9),
        decoration: BoxDecoration(
          color: const Color(0xFFF9FCFF),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: const Color(0xFFE1EAF3)),
        ),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: _screenBackground.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.calendar_month_rounded,
                size: 15,
                color: _flightBlue,
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'DEPARTURE DATE',
                    style: TextStyle(
                      color: _flightBlue,
                      fontWeight: FontWeight.w800,
                      fontSize: 9,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    controller.text,
                    style: const TextStyle(
                      color: _inputTextColor,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _travellerField() {
    const tapKey = 'travellers';
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _setTapped(tapKey, true),
      onTapUp: (_) => _setTapped(tapKey, false),
      onTapCancel: () => _setTapped(tapKey, false),
      onTap: _showTravellerSheet,
      child: Container(
        decoration: _fieldDecoration(tapKey),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            const Icon(Icons.person, color: _flightBlue, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'TRAVELLERS & CLASS',
                    style: TextStyle(
                      color: _flightBlue,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    _travellerInfo.summary,
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Icon(Icons.keyboard_arrow_down, color: _flightBlue),
          ],
        ),
      ),
    );
  }

  double _horizontalPaddingForWidth(double maxWidth) {
    if (maxWidth >= 1200) {
      return 32;
    }
    if (maxWidth >= 700) {
      return 24;
    }
    return 16;
  }

  Widget _buildSpecialOfferCarousel(double maxWidth) {
    final horizontalPadding = _horizontalPaddingForWidth(maxWidth);
    final promoHeight = maxWidth >= 800 ? 150.0 : 126.0;

    final slides = _promoSlides;

    return Column(
      children: [
        SizedBox(
          height: promoHeight,
          child: PageView.builder(
            controller: _promoPageController,
            onPageChanged: (index) {
              if (!mounted) return;
              setState(() {
                _activePromoIndex = index;
              });
            },
            itemCount: slides.length,
            itemBuilder: (context, index) {
              final slide = slides[index];

              return Container(
                margin: EdgeInsets.symmetric(horizontal: horizontalPadding),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  image: DecorationImage(
                    image: NetworkImage(slide.imageUrl),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: LinearGradient(
                      colors: [
                        slide.gradient.first.withValues(alpha: 0.62),
                        slide.gradient.last.withValues(alpha: 0.08),
                      ],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        slide.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        slide.heading,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        slide.subtitle,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(slides.length, (index) {
            final isActive = _activePromoIndex == index;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: isActive ? 18 : 10,
              height: 10,
              decoration: BoxDecoration(
                color: isActive ? _primaryBlue : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isActive ? _primaryBlue : Colors.grey,
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.black,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildPopularRoutes() {
    final routes = <({String label, String from, String to})>[
      (label: 'Delhi \u2192 Mumbai', from: 'Delhi', to: 'Mumbai'),
      (label: 'BLR \u2192 DEL', from: 'Bengaluru', to: 'New Delhi'),
      (label: 'BOM \u2192 GOI', from: 'Mumbai', to: 'Goa'),
      (label: 'DEL \u2192 HYD', from: 'New Delhi', to: 'Hyderabad'),
      (label: 'CCU \u2192 BOM', from: 'Kolkata', to: 'Mumbai'),
    ];

    return SizedBox(
      height: 40,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) {
          final route = routes[index];
          final tapKey = 'route_$index';
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (_) => _setTapped(tapKey, true),
            onTapUp: (_) => _setTapped(tapKey, false),
            onTapCancel: () => _setTapped(tapKey, false),
            onTap: () {
              setState(() {
                _fromController.text = route.from;
                _toController.text = route.to;
                if (_multiFromControllers.isNotEmpty) {
                  _multiFromControllers.first.text = route.from;
                }
                if (_multiToControllers.isNotEmpty) {
                  _multiToControllers.first.text = route.to;
                }
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              decoration: _fieldDecoration(tapKey),
              child: Text(
                route.label,
                style: const TextStyle(
                  color: _inputTextColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        },
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemCount: routes.length,
      ),
    );
  }
}

class _PromoSlideData {
  const _PromoSlideData({
    required this.gradient,
    required this.title,
    required this.heading,
    required this.subtitle,
    required this.imageUrl,
  });

  final List<Color> gradient;
  final String title;
  final String heading;
  final String subtitle;
  final String imageUrl;
}
