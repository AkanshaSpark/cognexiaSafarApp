// lib/screens/flight_results_screen.dart
// PART 1 of 3
import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'flight_details_screen.dart';
import 'flight_search_models.dart';

class FlightResultsScreen extends StatefulWidget {
  final FlightSearchParams searchParams;

  const FlightResultsScreen({super.key, required this.searchParams});

  @override
  State<FlightResultsScreen> createState() => _FlightResultsScreenState();
}

class _FlightResultsScreenState extends State<FlightResultsScreen> {
  static const Color _screenBackground = Color(0xFFE3F2FD);
  static const Color _softBorderBlue = Color(0xFFBBDEFB);
  static const Color _cardBorder = Color(0xFFD5E8F8);
  static const Color _primaryText = Color(0xFF212121);
  static const Color _secondaryText = Color(0xFF757575);

  static const List<String> _quickFilterChips = <String>[
    'Non-stop',
    '1 Stop',
    'Cheapest',
    'Morning',
    'Evening',
  ];

  static const List<_PromoSlideData> _promoSlides = [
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
      title: 'SPECIAL OFFER',
      heading: 'Best Flight Fares',
      subtitle: 'Book early and save more',
      imageUrl:
          'https://images.unsplash.com/photo-1436491865332-7a61a109cc05?w=600',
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
      PageController(viewportFraction: 0.91);
  final Random _mockRandom = Random();
  Timer? _promoTimer;
  int _activePromoIndex = 0;
  bool _searchAttempted = false;
  _ResultsLoadState _resultsLoadState = _ResultsLoadState.idle;
  List<Map<String, String>> _flightResults = <Map<String, String>>[];
  String _selectedSort = 'Price';
  bool _isQuickCheapestSelected = false;
  Map<String, dynamic>? _selectedFlightFilters;
  DateTime? _selectedTravelDate;
  int _mockLoadAttempt = 0;

  @override
  void initState() {
    super.initState();
    _promoTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!_promoPageController.hasClients) return;
      final nextPage = (_activePromoIndex + 1) % _promoSlides.length;
      _promoPageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
      );
    });
    _searchFlights();
  }

  @override
  void dispose() {
    _promoTimer?.cancel();
    _promoPageController.dispose();
    super.dispose();
  }

  String _cityToIata(String city) {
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
    final normalized = city.trim().toLowerCase();
    return cityMap[normalized] ?? city.trim().toUpperCase();
  }

  int _parsePrice(String value) {
    final digitsOnly = value.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(digitsOnly) ?? 0;
  }

  int _parseSeats(String value) {
    final digitsOnly = value.replaceAll(RegExp(r'[^0-9]'), '');
    final parsed = int.tryParse(digitsOnly);
    if (parsed == null) return -1;
    return parsed < 0 ? 0 : parsed;
  }

  int _parseTimeToMinutes(String value) {
    final split = value.split(':');
    if (split.length < 2) return 9999;
    final hour = int.tryParse(split[0]) ?? 0;
    final minute = int.tryParse(split[1]) ?? 0;
    return hour * 60 + minute;
  }

  int _parseDurationToMinutes(String value) {
    final normalized = value.trim().toLowerCase();
    if (RegExp(r'^\d+$').hasMatch(normalized)) return int.parse(normalized);
    int hours = 0;
    int minutes = 0;
    final hourMatch = RegExp(r'(\d+)h').firstMatch(normalized);
    if (hourMatch != null) hours = int.tryParse(hourMatch.group(1) ?? '0') ?? 0;
    final minuteMatch = RegExp(r'(\d+)m').firstMatch(normalized);
    if (minuteMatch != null) {
      minutes = int.tryParse(minuteMatch.group(1) ?? '0') ?? 0;
    }
    if (hours == 0 && minutes == 0) return 9999;
    return hours * 60 + minutes;
  }

  String _normalizeDuration(String value) {
    final normalized = value.trim();
    if (RegExp(r'^\d+$').hasMatch(normalized)) {
      final total = int.parse(normalized);
      final h = total ~/ 60;
      final m = total % 60;
      return '${h}h ${m.toString().padLeft(2, '0')}m';
    }
    return normalized.isEmpty ? '2h 00m' : normalized;
  }

  String _normalizeStops(String value) {
    final raw = value.trim();
    final lower = raw.toLowerCase();
    if (lower == '0' || lower == 'non stop' || lower == 'non-stop') {
      return 'Non-stop';
    }
    if (lower == '1' || lower == '1 stop') return '1 Stop';
    if (RegExp(r'^\d+$').hasMatch(lower)) return '$raw Stops';
    return raw.isEmpty ? 'Non-stop' : raw;
  }

  String _formatPriceDisplay(String value) {
    final number = _parsePrice(value);
    if (number == 0) return '\u20B90';
    final raw = number.toString();
    final buffer = StringBuffer();
    int count = 0;
    for (int i = raw.length - 1; i >= 0; i--) {
      buffer.write(raw[i]);
      count++;
      if (count % 3 == 0 && i != 0) buffer.write(',');
    }
    return '\u20B9${buffer.toString().split('').reversed.join()}';
  }

  String _formatCompactCurrency(int value) {
    final raw = value.toString();
    final buffer = StringBuffer();
    int count = 0;
    for (int i = raw.length - 1; i >= 0; i--) {
      buffer.write(raw[i]);
      count++;
      if (count % 3 == 0 && i != 0) buffer.write(',');
    }
    return '\u20B9${buffer.toString().split('').reversed.join()}';
  }

  // FIX: Simple sort — teeno options properly kaam karte hain
  List<Map<String, String>> _sortedFlights(List<Map<String, String>> flights) {
    final sorted = List<Map<String, String>>.from(flights);
    sorted.sort((a, b) {
      final normalizedA = _normalizeFlightData(a);
      final normalizedB = _normalizeFlightData(b);
      final priceCompare = _parsePrice(
        normalizedA['price'] ?? '0',
      ).compareTo(_parsePrice(normalizedB['price'] ?? '0'));
      final durationCompare = _parseDurationToMinutes(
        normalizedA['duration'] ?? '',
      ).compareTo(_parseDurationToMinutes(normalizedB['duration'] ?? ''));
      final departureCompare = _parseTimeToMinutes(
        normalizedA['depart'] ?? '',
      ).compareTo(_parseTimeToMinutes(normalizedB['depart'] ?? ''));
      switch (_selectedSort) {
        case 'Best':
          return priceCompare != 0 ? priceCompare : durationCompare;
        case 'Duration':
          return durationCompare != 0 ? durationCompare : priceCompare;
        case 'Departure Time':
          return departureCompare != 0 ? departureCompare : priceCompare;
        case 'Price':
        default:
          return priceCompare != 0 ? priceCompare : departureCompare;
      }
    });
    return sorted;
  }

  Map<String, int> _priceBoundsFromFlights() {
    if (_flightResults.isEmpty) return <String, int>{'min': 2000, 'max': 30000};
    final prices = _flightResults
        .map((f) => _parsePrice(f['price'] ?? '0'))
        .where((v) => v > 0)
        .toList();
    if (prices.isEmpty) return <String, int>{'min': 2000, 'max': 30000};
    prices.sort();
    return <String, int>{
      'min': prices.first,
      'max': prices.last > prices.first ? prices.last : prices.first + 5000,
    };
  }

  bool _isMorning(int minutes) => minutes >= 360 && minutes < 720;
  bool _isAfternoon(int minutes) => minutes >= 720 && minutes < 1080;
  bool _isEvening(int minutes) => minutes >= 1080 && minutes < 1440;
  bool _isNight(int minutes) => minutes >= 0 && minutes < 360;

  bool _matchesDepartureSlot(String departTime, Set<String> slots) {
    if (slots.isEmpty) return true;
    final minutes = _parseTimeToMinutes(departTime);
    final normalized = slots.map((s) => s.toLowerCase()).toSet();
    if (_isMorning(minutes) && normalized.contains('morning')) return true;
    if (_isAfternoon(minutes) && normalized.contains('afternoon')) return true;
    if (_isEvening(minutes) && normalized.contains('evening')) return true;
    if (_isNight(minutes) && normalized.contains('night')) return true;
    return false;
  }

  bool _matchesStops(String stops, Set<String> selectedStops) {
    if (selectedStops.isEmpty) return true;
    final lower = stops.toLowerCase();
    final normalized = selectedStops.map((s) => s.toLowerCase()).toSet();
    if (normalized.contains('non-stop') && lower.contains('non-stop')) {
      return true;
    }
    if (normalized.contains('1 stop') && lower.contains('1 stop')) return true;
    if (normalized.contains('1+ stops')) {
      final match = RegExp(r'(\d+)').firstMatch(lower);
      final count = int.tryParse(match?.group(1) ?? '');
      if (count != null && count >= 1) return true;
    }
    return false;
  }

  List<Map<String, String>> _applySelectedFilters(
    List<Map<String, String>> flights,
  ) {
    final activeFilters = _selectedFlightFilters;
    if (activeFilters == null) return flights;
    final priceBounds = _priceBoundsFromFlights();
    final priceMap = activeFilters['priceRange'] as Map<String, dynamic>?;
    final minPrice = (priceMap?['min'] as num?)?.toInt() ?? priceBounds['min']!;
    final maxPrice = (priceMap?['max'] as num?)?.toInt() ?? priceBounds['max']!;
    final selectedStops =
        ((activeFilters['stops'] as List<dynamic>?) ?? <dynamic>[])
            .whereType<String>()
            .toSet();
    final selectedDepartureSlots =
        ((activeFilters['departureTime'] as List<dynamic>?) ?? <dynamic>[])
            .whereType<String>()
            .toSet();
    final selectedArrivalSlots =
        ((activeFilters['arrivalTime'] as List<dynamic>?) ?? <dynamic>[])
            .whereType<String>()
            .toSet();
    final selectedAirlines =
        ((activeFilters['airlines'] as List<dynamic>?) ?? <dynamic>[])
            .whereType<String>()
            .map((a) => a.toLowerCase())
            .toSet();
    final selectedRefundTypes =
        ((activeFilters['refundType'] as List<dynamic>?) ?? <dynamic>[])
            .whereType<String>()
            .map((type) => type.toLowerCase())
            .toSet();

    return flights.where((flight) {
      final normalized = _normalizeFlightData(flight);
      final price = _parsePrice(normalized['price'] ?? '0');
      final stops = normalized['stops'] ?? '';
      final depart = normalized['depart'] ?? '00:00';
      final arrive = normalized['arrive'] ?? '00:00';
      final airline = (normalized['airline'] ?? '').toLowerCase();
      final refundType = (normalized['refundType'] ?? '').toLowerCase();
      return price >= minPrice &&
          price <= maxPrice &&
          _matchesStops(stops, selectedStops) &&
          _matchesDepartureSlot(depart, selectedDepartureSlots) &&
          _matchesDepartureSlot(arrive, selectedArrivalSlots) &&
          (selectedAirlines.isEmpty || selectedAirlines.contains(airline)) &&
          (selectedRefundTypes.isEmpty ||
              selectedRefundTypes.contains(refundType));
    }).toList();
  }

  List<String> _activeFilterLabels() {
    final labels = <String>[];
    if (_isQuickCheapestSelected) labels.add('Cheapest');
    final activeFilters = _selectedFlightFilters;
    if (activeFilters == null) return labels;
    final priceBounds = _priceBoundsFromFlights();
    final priceMap = activeFilters['priceRange'] as Map<String, dynamic>?;
    final minPrice = (priceMap?['min'] as num?)?.toInt() ?? priceBounds['min']!;
    final maxPrice = (priceMap?['max'] as num?)?.toInt() ?? priceBounds['max']!;
    if (minPrice > priceBounds['min']! || maxPrice < priceBounds['max']!) {
      labels.add(
        '${_formatCompactCurrency(minPrice)} - ${_formatCompactCurrency(maxPrice)}',
      );
    }
    labels.addAll(
      ((activeFilters['stops'] as List<dynamic>?) ?? <dynamic>[])
          .whereType<String>(),
    );
    labels.addAll(
      ((activeFilters['departureTime'] as List<dynamic>?) ?? <dynamic>[])
          .whereType<String>(),
    );
    labels.addAll(
      ((activeFilters['arrivalTime'] as List<dynamic>?) ?? <dynamic>[])
          .whereType<String>()
          .map((slot) => 'Arrive $slot'),
    );
    labels.addAll(
      ((activeFilters['airlines'] as List<dynamic>?) ?? <dynamic>[])
          .whereType<String>(),
    );
    labels.addAll(
      ((activeFilters['refundType'] as List<dynamic>?) ?? <dynamic>[])
          .whereType<String>(),
    );
    return labels;
  }

  Future<void> _openFilterScreen() async {
    final priceBounds = _priceBoundsFromFlights();
    final filters = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _FlightFilterBottomSheet(
        initialFilters: _selectedFlightFilters,
        initialSort: _selectedSort,
        minPrice: priceBounds['min']!,
        maxPrice: priceBounds['max']!,
      ),
    );
    if (filters != null) {
      setState(() {
        final nextFilters = <String, dynamic>{
          for (final entry in filters.entries)
            entry.key.toString(): entry.value,
        };
        final sortBy = nextFilters.remove('sortBy') as String?;
        if (sortBy != null) {
          _selectedSort = sortBy;
        }
        final priceMap = nextFilters['priceRange'] as Map<String, dynamic>?;
        final minPrice =
            (priceMap?['min'] as num?)?.toInt() ?? priceBounds['min']!;
        final maxPrice =
            (priceMap?['max'] as num?)?.toInt() ?? priceBounds['max']!;
        final stops = (nextFilters['stops'] as List<dynamic>?) ?? <dynamic>[];
        final departureTime =
            (nextFilters['departureTime'] as List<dynamic>?) ?? <dynamic>[];
        final arrivalTime =
            (nextFilters['arrivalTime'] as List<dynamic>?) ?? <dynamic>[];
        final airlines =
            (nextFilters['airlines'] as List<dynamic>?) ?? <dynamic>[];
        final refundType =
            (nextFilters['refundType'] as List<dynamic>?) ?? <dynamic>[];
        final hasAnyFilter = minPrice > priceBounds['min']! ||
            maxPrice < priceBounds['max']! ||
            stops.isNotEmpty ||
            departureTime.isNotEmpty ||
            arrivalTime.isNotEmpty ||
            airlines.isNotEmpty ||
            refundType.isNotEmpty;
        _selectedFlightFilters = hasAnyFilter ? nextFilters : null;
      });
    }
  }

  void _clearFlightFilters() {
    setState(() {
      _selectedFlightFilters = null;
      _isQuickCheapestSelected = false;
    });
  }

  bool _isQuickChipSelected(String chip) {
    if (chip == 'Cheapest') return _isQuickCheapestSelected;
    final activeFilters = _selectedFlightFilters;
    if (activeFilters == null) return false;
    if (chip == 'Non-stop' || chip == '1 Stop') {
      final stops = ((activeFilters['stops'] as List<dynamic>?) ?? <dynamic>[])
          .whereType<String>()
          .toSet();
      return stops.contains(chip);
    }
    if (chip == 'Morning' || chip == 'Evening') {
      final departureSlots =
          ((activeFilters['departureTime'] as List<dynamic>?) ?? <dynamic>[])
              .whereType<String>()
              .toSet();
      return departureSlots.contains(chip);
    }
    return false;
  }

  void _toggleQuickFilterChip(String chip) {
    setState(() {
      if (chip == 'Cheapest') {
        _isQuickCheapestSelected = !_isQuickCheapestSelected;
        if (_isQuickCheapestSelected) _selectedSort = 'Price';
        return;
      }
      final nextFilters = Map<String, dynamic>.from(
        _selectedFlightFilters ?? <String, dynamic>{},
      );
      String? key;
      if (chip == 'Non-stop' || chip == '1 Stop') {
        key = 'stops';
      } else if (chip == 'Morning' || chip == 'Evening') {
        key = 'departureTime';
      }
      if (key == null) return;
      final values = ((nextFilters[key] as List<dynamic>?) ?? <dynamic>[])
          .whereType<String>()
          .toList();
      if (values.contains(chip)) {
        values.remove(chip);
      } else {
        values.add(chip);
      }
      if (values.isEmpty) {
        nextFilters.remove(key);
      } else {
        nextFilters[key] = values;
      }
      _selectedFlightFilters = nextFilters.isEmpty ? null : nextFilters;
    });
  }

  String _formatHeaderDate(String value) {
    final parts = value.trim().split(' ');
    if (parts.length >= 2) return '${parts[0]} ${parts[1]}';
    return value.trim();
  }

  String _formatTravellerSummary() {
    final info = widget.searchParams.travellerInfo;
    final segments = <String>[];
    if (info.adults > 0) {
      segments.add('${info.adults} Adult${info.adults > 1 ? 's' : ''}');
    }
    if (info.children > 0) {
      segments.add('${info.children} Child${info.children > 1 ? 'ren' : ''}');
    }
    if (info.infants > 0) {
      segments.add('${info.infants} Infant${info.infants > 1 ? 's' : ''}');
    }
    if (segments.isEmpty) {
      return '${info.total} Traveller${info.total > 1 ? 's' : ''}';
    }
    return segments.join(', ');
  }

  Map<String, String> _normalizeFlightData(Map<String, String> raw) {
    final parsedSeats = _parseSeats(raw['seats'] ?? '');
    return <String, String>{
      ...raw,
      'duration': _normalizeDuration(raw['duration'] ?? ''),
      'stops': _normalizeStops(raw['stops'] ?? ''),
      'price': (_parsePrice(raw['price'] ?? '0')).toString(),
      'seats': parsedSeats >= 0 ? parsedSeats.toString() : '',
      'refundType': (raw['refundType'] ?? 'Refundable').trim(),
      'from': (raw['from'] ?? widget.searchParams.effectiveOrigin).trim(),
      'to': (raw['to'] ?? widget.searchParams.effectiveDestination).trim(),
    };
  }

  String _isoDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  List<Map<String, String>> _mockFlights() {
    final baseDate = _bookingBaseDate();
    final from = widget.searchParams.effectiveOrigin;
    final to = widget.searchParams.effectiveDestination;
    return <Map<String, String>>[
      <String, String>{
        'airline': 'IndiGo',
        'code': '6E-204',
        'depart': '06:10',
        'arrive': '08:15',
        'duration': '2h 05m',
        'stops': 'Non-stop',
        'price': '4500',
        'seats': '9',
        'refundType': 'Refundable',
        'date': _isoDate(baseDate),
        'from': from,
        'to': to,
      },
      <String, String>{
        'airline': 'Air India',
        'code': 'AI-865',
        'depart': '09:45',
        'arrive': '12:05',
        'duration': '2h 20m',
        'stops': '1 Stop',
        'price': '5200',
        'seats': '3',
        'refundType': 'Non-refundable',
        'date': _isoDate(baseDate),
        'from': from,
        'to': to,
      },
      <String, String>{
        'airline': 'Vistara',
        'code': 'UK-912',
        'depart': '14:05',
        'arrive': '16:10',
        'duration': '2h 05m',
        'stops': 'Non-stop',
        'price': '4800',
        'seats': '6',
        'refundType': 'Refundable',
        'date': _isoDate(baseDate),
        'from': from,
        'to': to,
      },
      <String, String>{
        'airline': 'Akasa Air',
        'code': 'QP-137',
        'depart': '19:20',
        'arrive': '21:45',
        'duration': '2h 25m',
        'stops': '1 Stop',
        'price': '5100',
        'seats': '2',
        'refundType': 'Non-refundable',
        'date': _isoDate(baseDate),
        'from': from,
        'to': to,
      },
      <String, String>{
        'airline': 'IndiGo',
        'code': '6E-622',
        'depart': '05:40',
        'arrive': '07:55',
        'duration': '2h 15m',
        'stops': 'Non-stop',
        'price': '4300',
        'seats': '4',
        'refundType': 'Refundable',
        'date': _isoDate(baseDate.add(const Duration(days: 1))),
        'from': from,
        'to': to,
      },
      <String, String>{
        'airline': 'SpiceJet',
        'code': 'SG-221',
        'depart': '12:40',
        'arrive': '15:00',
        'duration': '2h 20m',
        'stops': '1 Stop',
        'price': '4700',
        'seats': '5',
        'refundType': 'Non-refundable',
        'date': _isoDate(baseDate.add(const Duration(days: 1))),
        'from': from,
        'to': to,
      },
      <String, String>{
        'airline': 'Air India',
        'code': 'AI-438',
        'depart': '17:30',
        'arrive': '19:45',
        'duration': '2h 15m',
        'stops': 'Non-stop',
        'price': '4950',
        'seats': '8',
        'refundType': 'Refundable',
        'date': _isoDate(baseDate.add(const Duration(days: 2))),
        'from': from,
        'to': to,
      },
      <String, String>{
        'airline': 'Vistara',
        'code': 'UK-501',
        'depart': '21:55',
        'arrive': '00:25',
        'duration': '2h 30m',
        'stops': '1 Stop',
        'price': '4100',
        'seats': '7',
        'refundType': 'Non-refundable',
        'date': _isoDate(baseDate.add(const Duration(days: 2))),
        'from': from,
        'to': to,
      },
      <String, String>{
        'airline': 'Akasa Air',
        'code': 'QP-455',
        'depart': '08:20',
        'arrive': '10:20',
        'duration': '2h 00m',
        'stops': 'Non-stop',
        'price': '3900',
        'seats': '6',
        'refundType': 'Refundable',
        'date': _isoDate(baseDate.add(const Duration(days: 3))),
        'from': from,
        'to': to,
      },
      <String, String>{
        'airline': 'IndiGo',
        'code': '6E-319',
        'depart': '23:15',
        'arrive': '01:40',
        'duration': '2h 25m',
        'stops': '1 Stop',
        'price': '4600',
        'seats': '1',
        'refundType': 'Non-refundable',
        'date': _isoDate(baseDate.add(const Duration(days: 4))),
        'from': from,
        'to': to,
      },
    ];
  }

  _MockFetchOutcome _mockOutcomeForAttempt(int attempt) {
    if (attempt % 5 == 0) return _MockFetchOutcome.error;
    if (attempt % 3 == 0) return _MockFetchOutcome.empty;
    return _MockFetchOutcome.success;
  }

  Future<void> _searchFlights() async {
    final origin = widget.searchParams.effectiveOrigin.trim();
    final destination = widget.searchParams.effectiveDestination.trim();
    if (origin.isEmpty || destination.isEmpty) return;

    setState(() {
      _searchAttempted = true;
      _resultsLoadState = _ResultsLoadState.loading;
      _flightResults = <Map<String, String>>[];
      _selectedTravelDate = _parsedDepartureDate();
    });
    final delay = 800 + _mockRandom.nextInt(401);
    await Future<void>.delayed(Duration(milliseconds: delay));

    if (!mounted) return;
    final outcome = _mockOutcomeForAttempt(++_mockLoadAttempt);

    if (outcome == _MockFetchOutcome.error) {
      setState(() => _resultsLoadState = _ResultsLoadState.error);
      return;
    }
    if (outcome == _MockFetchOutcome.empty) {
      setState(() => _resultsLoadState = _ResultsLoadState.empty);
      return;
    }

    final normalized = _mockFlights().map(_normalizeFlightData).toList();

    setState(() {
      _resultsLoadState = normalized.isEmpty
          ? _ResultsLoadState.empty
          : _ResultsLoadState.success;
      _flightResults = normalized;
    });
  }
  // PART 2 of 3 — build() se _buildQuickFilterChips() tak

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _screenBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        foregroundColor: _primaryText,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${widget.searchParams.effectiveOrigin} → ${widget.searchParams.effectiveDestination}',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: _primaryText,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              '${_formatHeaderDate(widget.searchParams.effectiveDepartureDate)} • ${_formatTravellerSummary()} • ${widget.searchParams.travellerInfo.cabinLabel}',
              style: const TextStyle(
                fontSize: 11,
                color: _secondaryText,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        actions: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                icon: const Icon(Icons.tune_rounded),
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
                onPressed: _openFilterScreen,
              ),
              if (_activeFilterCount() > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    width: 16,
                    height: 16,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: FlightBrandColors.iconBackground,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      _activeFilterCount().toString(),
                      style: TextStyle(
                        color: FlightBrandColors.primaryBlue,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: _buildResultsSection(),
    );
  }

  int _activeFilterCount() {
    return _activeFilterLabels().length;
  }

  Widget _buildResultsSection() {
    if (_resultsLoadState == _ResultsLoadState.loading) {
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
        child: _buildLoadingState(),
      );
    }
    if (!_searchAttempted || _resultsLoadState == _ResultsLoadState.idle) {
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
        child: _buildPromptState(),
      );
    }
    if (_resultsLoadState == _ResultsLoadState.error) {
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
        child: _buildErrorState(),
      );
    }
    if (_resultsLoadState == _ResultsLoadState.empty ||
        _flightResults.isEmpty) {
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
        child: _buildEmptyState(),
      );
    }

    final filteredFlights = _applySelectedFilters(_flightResults);
    final listData = _sortedFlights(filteredFlights);
    final realAvailabilityByDate = _explicitBestSeatsByDate(listData);
    final hasRealInventory = realAvailabilityByDate.isNotEmpty;
    final requestedSelectedDate = _selectedOrBaseDate();
    final selectedDate = hasRealInventory
        ? _bestSelectableDate(requestedSelectedDate, realAvailabilityByDate)
        : requestedSelectedDate;

    if (hasRealInventory && !_isSameDate(selectedDate, requestedSelectedDate)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final current = _selectedTravelDate;
        if (current == null || !_isSameDate(_dateOnly(current), selectedDate)) {
          setState(() => _selectedTravelDate = selectedDate);
        }
      });
    }

    var visibleFlights = _flightsForSelectedDate(
      listData,
      selectedDate,
      enforceDateMatch: hasRealInventory,
    );
    if (_isQuickCheapestSelected) {
      visibleFlights = _cheapestFlights(visibleFlights);
    }
    final hasActiveFilters = _activeFilterLabels().isNotEmpty;
    final cheapestFlightId = _flightIdWithLowestPrice(visibleFlights);
    final fastestFlightId = _flightIdWithLowestDuration(visibleFlights);

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDateFareStrip(
                  listData,
                  selectedDate: selectedDate,
                  hasRealInventory: hasRealInventory,
                ),
                _buildPromoCarousel(),
                _buildQuickFilterChips(),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 24),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (hasActiveFilters) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _activeFilterLabels().map((label) {
                            return Chip(
                              visualDensity: VisualDensity.compact,
                              label: Text(
                                label,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: FlightBrandColors.primaryBlue,
                                ),
                              ),
                              backgroundColor: Colors.white,
                              side: const BorderSide(color: Color(0xFFBBDEFB)),
                            );
                          }).toList(),
                        ),
                      ),
                      TextButton(
                        onPressed: _clearFlightFilters,
                        style: TextButton.styleFrom(
                          foregroundColor: FlightBrandColors.primaryBlue,
                          overlayColor: Colors.transparent,
                        ),
                        child: const Text(
                          'Clear',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 12),
                if (visibleFlights.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFDDE7F5)),
                    ),
                    child: const Text(
                      'No flights match the selected filters. Try clearing filters.',
                      style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  )
                else
                  ...visibleFlights.map(
                    (f) => _flightCard(
                      f,
                      isCheapest: _flightId(f) == cheapestFlightId,
                      isFastest: _flightId(f) == fastestFlightId,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  DateTime _parsedDepartureDate() {
    final raw = widget.searchParams.effectiveDepartureDate.trim();
    final parts = raw.split(' ');
    if (parts.length >= 3) {
      const months = <String, int>{
        'jan': 1,
        'feb': 2,
        'mar': 3,
        'apr': 4,
        'may': 5,
        'jun': 6,
        'jul': 7,
        'aug': 8,
        'sep': 9,
        'oct': 10,
        'nov': 11,
        'dec': 12,
      };
      final day = int.tryParse(parts[0]) ?? DateTime.now().day;
      final month = months[parts[1].toLowerCase()] ?? DateTime.now().month;
      final year = int.tryParse(parts[2]) ?? DateTime.now().year;
      return DateTime(year, month, day);
    }
    return DateTime.now();
  }

  String _weekdayShort(int weekday) {
    const names = <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return names[((weekday - 1).clamp(0, 6) as num).toInt()];
  }

  String _monthShort(int month) {
    const names = <String>[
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
    return names[((month - 1).clamp(0, 11) as num).toInt()];
  }

  bool _isSameDate(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  DateTime _bookingBaseDate() => _dateOnly(_parsedDepartureDate());

  DateTime _bookingMaximumDate() =>
      _dateOnly(_bookingBaseDate().add(const Duration(days: 90)));

  DateTime _clampToBookingWindow(DateTime date) {
    final normalized = _dateOnly(date);
    final baseDate = _bookingBaseDate();
    final maximumDate = _bookingMaximumDate();
    if (normalized.isBefore(baseDate)) return baseDate;
    if (normalized.isAfter(maximumDate)) return maximumDate;
    return normalized;
  }

  DateTime _selectedOrBaseDate() =>
      _clampToBookingWindow(_selectedTravelDate ?? _bookingBaseDate());

  DateTime? _tryParseFlightDate(String raw) {
    final value = raw.trim();
    if (value.isEmpty) return null;
    final direct = DateTime.tryParse(value);
    if (direct != null) return _dateOnly(direct);
    final parts = value.split(' ');
    if (parts.length >= 3) {
      const months = <String, int>{
        'jan': 1,
        'feb': 2,
        'mar': 3,
        'apr': 4,
        'may': 5,
        'jun': 6,
        'jul': 7,
        'aug': 8,
        'sep': 9,
        'oct': 10,
        'nov': 11,
        'dec': 12,
      };
      final day = int.tryParse(parts[0]);
      final month = months[parts[1].toLowerCase()];
      final year = int.tryParse(parts[2]);
      if (day != null && month != null && year != null) {
        return DateTime(year, month, day);
      }
    }
    return null;
  }

  Map<DateTime, int> _explicitLowestFareByDate(
    List<Map<String, String>> flights,
  ) {
    final fares = <DateTime, int>{};
    final baseDate = _bookingBaseDate();
    final maximumDate = _bookingMaximumDate();
    for (final flight in flights) {
      final date = _tryParseFlightDate(flight['date'] ?? '');
      if (date == null) continue;
      if (date.isBefore(baseDate) || date.isAfter(maximumDate)) continue;
      final price = _parsePrice(flight['price'] ?? '0');
      if (price <= 0) continue;
      final existing = fares[date];
      if (existing == null || price < existing) fares[date] = price;
    }
    return fares;
  }

  MapEntry<DateTime, int>? _lowestFareEntry(Map<DateTime, int> faresByDate) {
    if (faresByDate.isEmpty) return null;
    final sorted = faresByDate.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));
    return sorted.first;
  }

  Map<DateTime, int> _explicitBestSeatsByDate(
    List<Map<String, String>> flights,
  ) {
    final seatsByDate = <DateTime, int>{};
    final baseDate = _bookingBaseDate();
    final maximumDate = _bookingMaximumDate();
    for (final flight in flights) {
      final date = _tryParseFlightDate(flight['date'] ?? '');
      if (date == null) continue;
      if (date.isBefore(baseDate) || date.isAfter(maximumDate)) continue;
      final seats = _parseSeats(flight['seats'] ?? '');
      if (seats < 0) continue;
      final existing = seatsByDate[date];
      if (existing == null || seats > existing) seatsByDate[date] = seats;
    }
    return seatsByDate;
  }

  _AvailabilityBucket _availabilityBucketForSeats(int? seats) {
    if (seats == null) return _AvailabilityBucket.disabled;
    if (seats <= 0) return _AvailabilityBucket.soldOut;
    if (seats <= 2) return _AvailabilityBucket.lastFew;
    if (seats <= 6) return _AvailabilityBucket.few;
    return _AvailabilityBucket.available;
  }

  Map<DateTime, int> _fallbackSeatsByDateRange({
    required DateTime startDate,
    required DateTime endDate,
  }) {
    final seatsByDate = <DateTime, int>{};
    if (endDate.isBefore(startDate)) return seatsByDate;
    final dayCount = endDate.difference(startDate).inDays;
    for (int i = 0; i <= dayCount; i++) {
      final date = _dateOnly(startDate.add(Duration(days: i)));
      final deterministic =
          ((date.year * 11) + (date.month * 7) + date.day) % 10;
      if (deterministic <= 1) {
        seatsByDate[date] = 0;
      } else if (deterministic <= 3) {
        seatsByDate[date] = 2;
      } else if (deterministic <= 6) {
        seatsByDate[date] = 5;
      } else {
        seatsByDate[date] = 11;
      }
    }
    return seatsByDate;
  }

  _AvailabilityBucket _fallbackFlightBucket(
    Map<String, String> flight,
    DateTime selectedDate,
  ) {
    final seed = (flight['code'] ?? '').hashCode ^
        (flight['price'] ?? '').hashCode ^
        selectedDate.day ^
        selectedDate.month;
    final mod = seed.abs() % 10;
    if (mod <= 1) return _AvailabilityBucket.soldOut;
    if (mod <= 3) return _AvailabilityBucket.lastFew;
    if (mod <= 6) return _AvailabilityBucket.few;
    return _AvailabilityBucket.available;
  }

  String _availabilityLabel(_AvailabilityBucket bucket) {
    switch (bucket) {
      case _AvailabilityBucket.available:
        return 'Available';
      case _AvailabilityBucket.few:
        return 'Few seats';
      case _AvailabilityBucket.lastFew:
        return 'Last seats';
      case _AvailabilityBucket.soldOut:
        return 'Sold out';
      case _AvailabilityBucket.disabled:
        return 'No data';
    }
  }

  String _flightAvailabilityLabel(
    Map<String, String> flight,
    DateTime selectedDate,
  ) {
    final seats = _parseSeats(flight['seats'] ?? '');
    if (seats >= 0) {
      if (seats <= 0) return 'Sold out';
      if (seats == 1) return '1 seat left';
      return '$seats seats left';
    }
    return _availabilityLabel(_fallbackFlightBucket(flight, selectedDate));
  }

  DateTime _bestSelectableDate(
    DateTime selectedDate,
    Map<DateTime, int> realFareByDate,
  ) {
    final normalizedSelected = _clampToBookingWindow(selectedDate);
    if (realFareByDate.isEmpty ||
        realFareByDate.containsKey(normalizedSelected)) {
      return normalizedSelected;
    }
    final sortedDates = realFareByDate.keys.toList()..sort();
    for (final date in sortedDates) {
      if (!date.isBefore(normalizedSelected)) return date;
    }
    return sortedDates.first;
  }

  Map<DateTime, _CalendarDayData> _monthAvailabilityData(
    DateTime month,
    List<Map<String, String>> sourceFlights,
    Map<DateTime, int> fallbackSeatsByDate,
  ) {
    final nextMonth = DateTime(month.year, month.month + 1, 1);
    final dayCount = nextMonth.subtract(const Duration(days: 1)).day;
    final baseDate = _bookingBaseDate();
    final maximumDate = _bookingMaximumDate();
    final explicitSeats = _explicitBestSeatsByDate(sourceFlights);
    final dayData = <DateTime, _CalendarDayData>{};

    for (int day = 1; day <= dayCount; day++) {
      final date = DateTime(month.year, month.month, day);
      final normalizedDate = _dateOnly(date);
      if (normalizedDate.isBefore(baseDate) ||
          normalizedDate.isAfter(maximumDate)) {
        dayData[normalizedDate] = const _CalendarDayData(
          seats: null,
          isAvailable: false,
          bucket: _AvailabilityBucket.disabled,
        );
        continue;
      }
      final explicitSeatCount = explicitSeats[normalizedDate];
      if (explicitSeatCount != null) {
        dayData[normalizedDate] = _CalendarDayData(
          seats: explicitSeatCount,
          isAvailable: explicitSeatCount > 0,
          bucket: _availabilityBucketForSeats(explicitSeatCount),
        );
        continue;
      }
      final fallbackSeats = fallbackSeatsByDate[normalizedDate];
      if (fallbackSeats != null) {
        dayData[normalizedDate] = _CalendarDayData(
          seats: fallbackSeats,
          isAvailable: fallbackSeats > 0,
          bucket: _availabilityBucketForSeats(fallbackSeats),
        );
        continue;
      }
      dayData[normalizedDate] = const _CalendarDayData(
        seats: null,
        isAvailable: false,
        bucket: _AvailabilityBucket.disabled,
      );
    }
    return dayData;
  }

  Map<DateTime, _CalendarDayData> _availabilityDataForRange({
    required DateTime startDate,
    required DateTime endDate,
    required List<Map<String, String>> sourceFlights,
    required Map<DateTime, int> fallbackSeatsByDate,
  }) {
    final explicitSeats = _explicitBestSeatsByDate(sourceFlights);
    final dayData = <DateTime, _CalendarDayData>{};
    var current = _dateOnly(startDate);
    final rangeEnd = _dateOnly(endDate);
    final baseDate = _bookingBaseDate();
    final maximumDate = _bookingMaximumDate();

    while (!current.isAfter(rangeEnd)) {
      if (current.isBefore(baseDate) || current.isAfter(maximumDate)) {
        dayData[current] = const _CalendarDayData(
          seats: null,
          isAvailable: false,
          bucket: _AvailabilityBucket.disabled,
        );
      } else {
        final explicitSeatCount = explicitSeats[current];
        if (explicitSeatCount != null) {
          dayData[current] = _CalendarDayData(
            seats: explicitSeatCount,
            isAvailable: explicitSeatCount > 0,
            bucket: _availabilityBucketForSeats(explicitSeatCount),
          );
        } else {
          final fallbackSeats = fallbackSeatsByDate[current];
          if (fallbackSeats != null) {
            dayData[current] = _CalendarDayData(
              seats: fallbackSeats,
              isAvailable: fallbackSeats > 0,
              bucket: _availabilityBucketForSeats(fallbackSeats),
            );
          } else {
            dayData[current] = const _CalendarDayData(
              seats: null,
              isAvailable: false,
              bucket: _AvailabilityBucket.disabled,
            );
          }
        }
      }
      current = _dateOnly(current.add(const Duration(days: 1)));
    }

    return dayData;
  }

  List<Map<String, String>> _flightsForSelectedDate(
    List<Map<String, String>> flights,
    DateTime selectedDate, {
    required bool enforceDateMatch,
  }) {
    if (!enforceDateMatch) return flights;
    final flightsWithDate = flights
        .where((f) => _tryParseFlightDate(f['date'] ?? '') != null)
        .toList();
    if (flightsWithDate.isEmpty) return flights;
    return flightsWithDate.where((flight) {
      final parsedDate = _tryParseFlightDate(flight['date'] ?? '');
      return parsedDate != null && _isSameDate(parsedDate, selectedDate);
    }).toList();
  }

  Future<void> _onCalendarIconTap() async {
    final listData = _sortedFlights(_applySelectedFilters(_flightResults));
    final realAvailabilityByDate = _explicitBestSeatsByDate(listData);
    final lowestFareByDate = _explicitLowestFareByDate(listData);
    final lowestFareEntry = _lowestFareEntry(lowestFareByDate);
    final hasRealInventory = realAvailabilityByDate.isNotEmpty;
    final baseDate = _bookingBaseDate();
    final maximumDate = _bookingMaximumDate();
    final selectedDate = _selectedOrBaseDate();
    final fallbackSeatsByDate = hasRealInventory
        ? <DateTime, int>{}
        : _fallbackSeatsByDateRange(
            startDate: baseDate,
            endDate: maximumDate,
          );
    final initialDate = hasRealInventory
        ? _bestSelectableDate(selectedDate, realAvailabilityByDate)
        : selectedDate;

    final picked = await showModalBottomSheet<DateTime>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _FlightDateCalendarSheet(
          initialSelectedDate: initialDate,
          minimumDate: baseDate,
          maximumDate: maximumDate,
          monthDataBuilder: (month) =>
              _monthAvailabilityData(month, listData, fallbackSeatsByDate),
          monthLabelBuilder: _monthShort,
          statusLabelBuilder: _availabilityLabel,
          lowestFareDate: lowestFareEntry?.key,
          lowestFarePrice: lowestFareEntry?.value,
        );
      },
    );
    if (!mounted || picked == null) return;
    setState(() => _selectedTravelDate = _dateOnly(picked));
  }

  // FIX: Date strip compact — kam jagah leta hai
  Widget _buildDateFareStrip(
    List<Map<String, String>> listData, {
    required DateTime selectedDate,
    required bool hasRealInventory,
  }) {
    final maximumDate = _bookingMaximumDate();
    final fallbackSeatsByDate = hasRealInventory
        ? <DateTime, int>{}
        : _fallbackSeatsByDateRange(
            startDate: selectedDate,
            endDate: maximumDate,
          );
    final stripData = _availabilityDataForRange(
      startDate: selectedDate,
      endDate: maximumDate,
      sourceFlights: listData,
      fallbackSeatsByDate: fallbackSeatsByDate,
    );
    final selectedDayData = stripData[selectedDate];
    final availabilityText = selectedDayData?.seats != null
        ? _availabilityLabel(
            selectedDayData?.bucket ?? _AvailabilityBucket.disabled,
          )
        : 'No data';
    final stateColor = _bucketColor(
      selectedDayData?.bucket ?? _AvailabilityBucket.disabled,
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cardBorder),
        boxShadow: [
          BoxShadow(
            color: FlightBrandColors.primaryBlue.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 11, 10, 11),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Flexible(
                  child: Text(
                    '${_weekdayShort(selectedDate.weekday)}, ${selectedDate.day} ${_monthShort(selectedDate.month)} ${selectedDate.year}',
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: stateColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  availabilityText,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: stateColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 54,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: stripData.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 6),
                      itemBuilder: (context, index) {
                        final date = _dateOnly(
                          selectedDate.add(Duration(days: index)),
                        );
                        final isSelected = _isSameDate(date, selectedDate);
                        final dayData = stripData[date] ??
                            const _CalendarDayData(
                              seats: null,
                              isAvailable: false,
                              bucket: _AvailabilityBucket.disabled,
                            );
                        final bucket = dayData.bucket;
                        return GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: dayData.isAvailable
                              ? () => setState(() => _selectedTravelDate = date)
                              : null,
                          child: Container(
                            width: 84,
                            height: 54,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSelected
                                    ? FlightBrandColors.primaryBlue
                                    : _cardBorder,
                                width: isSelected ? 1.4 : 1,
                              ),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: FlightBrandColors.primaryBlue
                                            .withValues(alpha: 0.08),
                                        blurRadius: 10,
                                        offset: const Offset(0, 3),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${_weekdayShort(date.weekday)}, ${date.day}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: isSelected
                                        ? AppTheme.primaryColor
                                        : Colors.blueGrey.shade700,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  _availabilityLabel(bucket),
                                  style: TextStyle(
                                    fontSize: 10.8,
                                    fontWeight: FontWeight.w800,
                                    color: isSelected
                                        ? AppTheme.primaryColor
                                        : _bucketColor(bucket),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _onCalendarIconTap,
                  child: Container(
                    width: 84,
                    height: 54,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: _softBorderBlue),
                    ),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 16,
                          color: FlightBrandColors.primaryBlue,
                        ),
                        SizedBox(height: 3),
                        Text(
                          'Calendar',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: FlightBrandColors.primaryBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPromoCarousel() {
    const promoHeight = 92.0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          SizedBox(
            height: promoHeight,
            child: PageView.builder(
              controller: _promoPageController,
              clipBehavior: Clip.none,
              padEnds: true,
              onPageChanged: (index) {
                if (!mounted) return;
                setState(() => _activePromoIndex = index);
              },
              itemCount: _promoSlides.length,
              itemBuilder: (context, index) {
                final slide = _promoSlides[index];
                return AnimatedBuilder(
                  animation: _promoPageController,
                  builder: (context, child) {
                    final page = _promoPageController.hasClients
                        ? (_promoPageController.page ??
                            _activePromoIndex.toDouble())
                        : _activePromoIndex.toDouble();
                    final distance = (page - index).abs().clamp(0.0, 1.0);
                    final focus = 1.0 - distance;

                    return Opacity(
                      opacity: 0.78 + (focus * 0.22),
                      child: Transform.scale(
                        scale: 0.985 + (focus * 0.015),
                        child: child,
                      ),
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      image: DecorationImage(
                        image: NetworkImage(slide.imageUrl),
                        fit: BoxFit.cover,
                      ),
                    ),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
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
                              fontSize: 9.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            slide.heading,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            slide.subtitle,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_promoSlides.length, (index) {
              final isActive = _activePromoIndex == index;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: isActive ? 18 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: isActive
                      ? FlightBrandColors.primaryBlue
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isActive
                        ? FlightBrandColors.primaryBlue
                        : const Color(0xFFB0BEC5),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  // FIX: padding added so first chip not cut off
  Widget _buildQuickFilterChips() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SizedBox(
        height: 40,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          // FIX: left padding so first chip fully visible
          padding: const EdgeInsets.only(left: 2, right: 8),
          itemCount: _quickFilterChips.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final chip = _quickFilterChips[index];
            final selected = _isQuickChipSelected(chip);
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _toggleQuickFilterChip(chip),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color:
                        selected ? FlightBrandColors.primaryBlue : _cardBorder,
                    width: selected ? 1.4 : 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: FlightBrandColors.primaryBlue.withValues(
                        alpha: selected ? 0.08 : 0.03,
                      ),
                      blurRadius: selected ? 10 : 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  chip,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: selected
                        ? FlightBrandColors.primaryBlue
                        : AppTheme.textPrimary,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Fetching live fares...',
          style: TextStyle(
            color: Colors.blueGrey.shade700,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        ...List.generate(3, (index) {
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2EAF5)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF2FD),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        height: 10,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF2FD),
                          borderRadius: BorderRadius.circular(100),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  height: 10,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF2FD),
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  height: 10,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF2FD),
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildPromptState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDFE8F5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Start your search',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Choose route, date, travellers, and tap Search Flights.',
            style: TextStyle(color: Colors.blueGrey.shade600, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDFE8F5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'No flights available',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Try different filters or tap retry to load another fare snapshot.',
            style: TextStyle(color: Colors.blueGrey.shade600, fontSize: 12),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: _searchFlights,
              style: OutlinedButton.styleFrom(
                foregroundColor: FlightBrandColors.primaryBlue,
                side: const BorderSide(color: Color(0xFFBBDEFB)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Retry',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDFE8F5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Could not fetch fares',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Something went wrong in this mock run. Tap retry to try again.',
            style: TextStyle(color: Colors.blueGrey.shade600, fontSize: 12),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _searchFlights,
              style: ElevatedButton.styleFrom(
                backgroundColor: FlightBrandColors.primaryBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Retry',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _flightId(Map<String, String> flight) {
    final normalized = _normalizeFlightData(flight);
    return [
      normalized['code'] ?? '',
      normalized['depart'] ?? '',
      normalized['arrive'] ?? '',
      normalized['date'] ?? '',
      normalized['price'] ?? '',
    ].join('|');
  }

  String? _flightIdWithLowestPrice(List<Map<String, String>> flights) {
    if (flights.isEmpty) return null;
    final sorted = List<Map<String, String>>.from(flights)
      ..sort((a, b) {
        return _parsePrice(
          a['price'] ?? '0',
        ).compareTo(_parsePrice(b['price'] ?? '0'));
      });
    return _flightId(sorted.first);
  }

  List<Map<String, String>> _cheapestFlights(
    List<Map<String, String>> flights,
  ) {
    if (flights.isEmpty) return flights;
    final lowestPrice = flights
        .map((flight) => _parsePrice(flight['price'] ?? '0'))
        .where((price) => price > 0)
        .fold<int?>(null, (lowest, price) {
      if (lowest == null || price < lowest) return price;
      return lowest;
    });
    if (lowestPrice == null) return flights;
    return flights.where((flight) {
      return _parsePrice(flight['price'] ?? '0') == lowestPrice;
    }).toList();
  }

  String? _flightIdWithLowestDuration(List<Map<String, String>> flights) {
    if (flights.isEmpty) return null;
    final sorted = List<Map<String, String>>.from(flights)
      ..sort((a, b) {
        return _parseDurationToMinutes(
          a['duration'] ?? '',
        ).compareTo(_parseDurationToMinutes(b['duration'] ?? ''));
      });
    return _flightId(sorted.first);
  }

  Widget _flightTagChip({
    required String label,
    required Color background,
    required Color foreground,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: foreground.withValues(alpha: 0.20)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _flightCard(
    Map<String, String> flight, {
    required bool isCheapest,
    required bool isFastest,
  }) {
    final normalized = _normalizeFlightData(flight);
    final stops = normalized['stops'] ?? 'Non-stop';
    final airline = normalized['airline'] ?? 'Flight';
    final code = normalized['code'] ?? 'N/A';
    final depart = normalized['depart'] ?? '--:--';
    final arrive = normalized['arrive'] ?? '--:--';
    final from = normalized['from'] ?? widget.searchParams.effectiveOrigin;
    final to = normalized['to'] ?? widget.searchParams.effectiveDestination;
    final duration = normalized['duration'] ?? '2h 00m';
    final rawPrice = normalized['price'] ?? '0';
    final priceDisplay = _formatPriceDisplay(rawPrice);
    final fromCode = _airportCode(from);
    final toCode = _airportCode(to);
    final isNonStop = stops.toLowerCase().contains('non-stop');
    final selectedDate = _selectedOrBaseDate();
    final seats = _parseSeats(normalized['seats'] ?? '');
    final availabilityBucket = seats >= 0
        ? _availabilityBucketForSeats(seats)
        : _fallbackFlightBucket(normalized, selectedDate);
    final availabilityLabel = _flightAvailabilityLabel(
      normalized,
      selectedDate,
    );
    final availabilityColor = _bucketColor(availabilityBucket);
    final selectedDateLabel =
        '${selectedDate.day} ${_monthShort(selectedDate.month)} ${selectedDate.year}';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _cardBorder),
        boxShadow: [
          BoxShadow(
            color: FlightBrandColors.primaryBlue.withValues(alpha: 0.065),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => FlightDetailsScreen(
                  airline: airline,
                  flightCode: code,
                  from: from,
                  to: to,
                  departTime: depart,
                  arriveTime: arrive,
                  duration: duration,
                  stops: stops,
                  price: rawPrice,
                  date: selectedDateLabel,
                  travellerClass: widget.searchParams.travellerInfo.summary,
                ),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: _softBorderBlue),
                      ),
                      child: const Icon(
                        Icons.flight_rounded,
                        color: FlightBrandColors.primaryBlue,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            airline,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                              fontSize: 14,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            code,
                            style: TextStyle(
                              color: _secondaryText,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (isCheapest || isFastest) ...[
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                if (isCheapest)
                                  _flightTagChip(
                                    label: 'Cheapest',
                                    background: const Color(0xFFE6F4EA),
                                    foreground: const Color(0xFF4CAF50),
                                  ),
                                if (isFastest)
                                  _flightTagChip(
                                    label: 'Fastest',
                                    background: const Color(0xFFEAF3FF),
                                    foreground: FlightBrandColors.primaryBlue,
                                  ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          priceDisplay,
                          style: const TextStyle(
                            color: FlightBrandColors.primaryBlue,
                            fontWeight: FontWeight.w900,
                            fontSize: 20,
                            height: 1.0,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'per person',
                          style: TextStyle(
                            color: _secondaryText,
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: availabilityColor.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: availabilityColor.withValues(alpha: 0.28),
                            ),
                          ),
                          child: Text(
                            availabilityLabel,
                            style: TextStyle(
                              color: availabilityColor,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        depart,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 5,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: _softBorderBlue,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              Expanded(
                                child: Divider(
                                  color: _softBorderBlue,
                                  thickness: 1,
                                  height: 1,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                child: Icon(
                                  Icons.flight,
                                  size: 14,
                                  color: FlightBrandColors.primaryBlue,
                                ),
                              ),
                              Expanded(
                                child: Divider(
                                  color: _softBorderBlue,
                                  thickness: 1,
                                  height: 1,
                                ),
                              ),
                              Container(
                                width: 5,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: _softBorderBlue,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            duration,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: _secondaryText,
                              fontWeight: FontWeight.w500,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Text(
                        arrive,
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        fromCode,
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isNonStop
                              ? const Color(0xFF4CAF50).withValues(alpha: 0.35)
                              : const Color(0xFFFF9800).withValues(alpha: 0.35),
                        ),
                      ),
                      child: Text(
                        stops,
                        style: TextStyle(
                          color: isNonStop
                              ? const Color(0xFF4CAF50)
                              : const Color(0xFFFF9800),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        toCode,
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _airportCode(String city) {
    final value = city.trim();
    if (value.isEmpty) return '---';
    if (RegExp(r'^[A-Za-z]{3}$').hasMatch(value)) return value.toUpperCase();
    final code = _cityToIata(value).trim().toUpperCase();
    if (RegExp(r'^[A-Z]{3}$').hasMatch(code)) return code;
    final letters = value.replaceAll(RegExp(r'[^A-Za-z]'), '').toUpperCase();
    if (letters.length >= 3) return letters.substring(0, 3);
    return letters.padRight(3, 'X');
  }

  Color _bucketColor(_AvailabilityBucket bucket) {
    switch (bucket) {
      case _AvailabilityBucket.available:
        return const Color(0xFF4CAF50);
      case _AvailabilityBucket.few:
        return const Color(0xFFFF9800);
      case _AvailabilityBucket.lastFew:
        return const Color(0xFFF44336);
      case _AvailabilityBucket.soldOut:
        return const Color(0xFF6E7786);
      case _AvailabilityBucket.disabled:
        return const Color(0xFF8B96A8);
    }
  }
}
// PART 3 of 3 — Enums, helper classes, calendar sheet
// Yeh Part 1 + Part 2 ke baad file ke end mein aata hai

enum _ResultsLoadState { idle, loading, success, empty, error }

enum _MockFetchOutcome { success, empty, error }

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

class _FlightFilterBottomSheet extends StatefulWidget {
  final Map<String, dynamic>? initialFilters;
  final String initialSort;
  final int minPrice;
  final int maxPrice;

  const _FlightFilterBottomSheet({
    required this.initialFilters,
    required this.initialSort,
    required this.minPrice,
    required this.maxPrice,
  });

  @override
  State<_FlightFilterBottomSheet> createState() =>
      _FlightFilterBottomSheetState();
}

class _FlightFilterBottomSheetState extends State<_FlightFilterBottomSheet> {
  static const Color _sheetBackground = Color(0xFFF4FAFF);
  static const Color _softBorderBlue = Color(0xFFBBDEFB);
  static const Color _sheetDivider = Color(0xFFE4EEF8);

  static const Map<String, String> _sortValueByLabel = <String, String>{
    'Cheapest': 'Price',
    'Fastest': 'Duration',
    'Best': 'Best',
    'Earliest Departure': 'Departure Time',
  };

  static const List<String> _timeSlots = <String>[
    'Morning',
    'Afternoon',
    'Evening',
    'Night',
  ];
  static const List<String> _stopOptions = <String>[
    'Non-stop',
    '1 Stop',
    '1+ Stops',
  ];
  static const List<String> _airlineOptions = <String>[
    'IndiGo',
    'Air India',
    'Vistara',
    'Akasa Air',
  ];
  static const List<String> _refundOptions = <String>[
    'Refundable',
    'Non-refundable',
  ];

  late double _priceFloor;
  late double _priceCeiling;
  late RangeValues _priceRange;
  late String _selectedSort;
  late Set<String> _selectedDepartureTimes;
  late Set<String> _selectedArrivalTimes;
  late Set<String> _selectedStops;
  late Set<String> _selectedAirlines;
  late Set<String> _selectedRefundTypes;

  @override
  void initState() {
    super.initState();
    _priceFloor = widget.minPrice.toDouble();
    _priceCeiling = widget.maxPrice > widget.minPrice
        ? widget.maxPrice.toDouble()
        : widget.minPrice.toDouble() + 1000;
    final price = widget.initialFilters?['priceRange'] as Map<String, dynamic>?;
    final initialMin = (price?['min'] as num?)?.toDouble() ?? _priceFloor;
    final initialMax = (price?['max'] as num?)?.toDouble() ?? _priceCeiling;
    final clampedMin = initialMin.clamp(_priceFloor, _priceCeiling).toDouble();
    final clampedMax = initialMax.clamp(_priceFloor, _priceCeiling).toDouble();
    _priceRange = RangeValues(
      clampedMin <= clampedMax ? clampedMin : clampedMax,
      clampedMin <= clampedMax ? clampedMax : clampedMin,
    );
    _selectedSort = _sortValueByLabel.containsValue(widget.initialSort)
        ? widget.initialSort
        : 'Price';
    _selectedDepartureTimes =
        ((widget.initialFilters?['departureTime'] as List<dynamic>?) ??
                <dynamic>[])
            .whereType<String>()
            .toSet();
    _selectedArrivalTimes =
        ((widget.initialFilters?['arrivalTime'] as List<dynamic>?) ??
                <dynamic>[])
            .whereType<String>()
            .toSet();
    _selectedStops =
        ((widget.initialFilters?['stops'] as List<dynamic>?) ?? <dynamic>[])
            .whereType<String>()
            .toSet();
    _selectedAirlines =
        ((widget.initialFilters?['airlines'] as List<dynamic>?) ?? <dynamic>[])
            .whereType<String>()
            .toSet();
    _selectedRefundTypes =
        ((widget.initialFilters?['refundType'] as List<dynamic>?) ??
                <dynamic>[])
            .whereType<String>()
            .toSet();
  }

  String _formatCurrency(num value) {
    final text = value.round().toString();
    final buffer = StringBuffer();
    int count = 0;
    for (int i = text.length - 1; i >= 0; i--) {
      buffer.write(text[i]);
      count++;
      if (count % 3 == 0 && i != 0) buffer.write(',');
    }
    return '\u20B9${buffer.toString().split('').reversed.join()}';
  }

  void _reset() {
    setState(() {
      _selectedSort = 'Price';
      _priceRange = RangeValues(_priceFloor, _priceCeiling);
      _selectedDepartureTimes.clear();
      _selectedArrivalTimes.clear();
      _selectedStops.clear();
      _selectedAirlines.clear();
      _selectedRefundTypes.clear();
    });
  }

  void _toggleValue(Set<String> values, String value) {
    setState(() {
      if (values.contains(value)) {
        values.remove(value);
      } else {
        values.add(value);
      }
    });
  }

  String _sortLabelForValue(String value) {
    return _sortValueByLabel.entries
        .firstWhere(
          (entry) => entry.value == value,
          orElse: () => const MapEntry<String, String>('Cheapest', 'Price'),
        )
        .key;
  }

  Widget _choiceItem({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    EdgeInsetsGeometry padding =
        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOut,
        padding: padding,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: selected ? FlightBrandColors.primaryBlue : _softBorderBlue,
            width: selected ? 1.4 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: FlightBrandColors.primaryBlue.withValues(
                alpha: selected ? 0.075 : 0.02,
              ),
              blurRadius: selected ? 10 : 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: selected
                ? FlightBrandColors.primaryBlue
                : const Color(0xFF212121),
          ),
        ),
      ),
    );
  }

  Widget _section({
    required String title,
    required Widget child,
    double topSpacing = 18,
  }) {
    return Padding(
      padding: EdgeInsets.only(top: topSpacing),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 3,
                height: 13,
                decoration: BoxDecoration(
                  color: FlightBrandColors.primaryBlue,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(width: 7),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF212121),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _choiceWrap({
    required List<String> options,
    required Set<String> selectedValues,
  }) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((option) {
        final selected = selectedValues.contains(option);
        return _choiceItem(
          label: option,
          selected: selected,
          onTap: () => _toggleValue(selectedValues, option),
        );
      }).toList(),
    );
  }

  Widget _horizontalChoices({
    required List<String> options,
    required Set<String> selectedValues,
  }) {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(right: 4),
        itemCount: options.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final option = options[index];
          final selected = selectedValues.contains(option);
          return _choiceItem(
            label: option,
            selected: selected,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            onTap: () => _toggleValue(selectedValues, option),
          );
        },
      ),
    );
  }

  Widget _sortSection() {
    final selectedLabel = _sortLabelForValue(_selectedSort);
    return _section(
      title: 'SORT BY',
      topSpacing: 10,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: _sortValueByLabel.entries.map((entry) {
          final selected = selectedLabel == entry.key;
          return _choiceItem(
            label: entry.key,
            selected: selected,
            onTap: () => setState(() => _selectedSort = entry.value),
          );
        }).toList(),
      ),
    );
  }

  Widget _priceSection() {
    return _section(
      title: 'PRICE RANGE',
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _softBorderBlue),
          boxShadow: [
            BoxShadow(
              color: FlightBrandColors.primaryBlue.withValues(alpha: 0.035),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatCurrency(_priceRange.start),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF212121),
                  ),
                ),
                Text(
                  _formatCurrency(_priceRange.end),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF212121),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: FlightBrandColors.primaryBlue,
                inactiveTrackColor: const Color(0xFFE3F2FD),
                thumbColor: FlightBrandColors.primaryBlue,
                overlayColor: Colors.transparent,
                rangeThumbShape: const RoundRangeSliderThumbShape(
                  enabledThumbRadius: 6,
                  pressedElevation: 0,
                ),
                rangeTrackShape: const RoundedRectRangeSliderTrackShape(),
                trackHeight: 3.5,
                tickMarkShape: const RoundSliderTickMarkShape(
                  tickMarkRadius: 1,
                ),
                activeTickMarkColor: Colors.white,
                inactiveTickMarkColor: _softBorderBlue,
              ),
              child: RangeSlider(
                values: _priceRange,
                min: _priceFloor,
                max: _priceCeiling,
                divisions:
                    ((_priceCeiling - _priceFloor) / 200).clamp(1, 60).round(),
                labels: RangeLabels(
                  _formatCurrency(_priceRange.start),
                  _formatCurrency(_priceRange.end),
                ),
                onChanged: (value) => setState(() => _priceRange = value),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _apply() {
    final next = <String, dynamic>{
      'sortBy': _selectedSort,
      'priceRange': <String, int>{
        'min': _priceRange.start.round(),
        'max': _priceRange.end.round(),
      },
    };
    if (_selectedDepartureTimes.isNotEmpty) {
      next['departureTime'] = _selectedDepartureTimes.toList()..sort();
    }
    if (_selectedArrivalTimes.isNotEmpty) {
      next['arrivalTime'] = _selectedArrivalTimes.toList()..sort();
    }
    if (_selectedStops.isNotEmpty) {
      next['stops'] = _selectedStops.toList()..sort();
    }
    if (_selectedAirlines.isNotEmpty) {
      next['airlines'] = _selectedAirlines.toList()..sort();
    }
    if (_selectedRefundTypes.isNotEmpty) {
      next['refundType'] = _selectedRefundTypes.toList()..sort();
    }
    Navigator.pop(context, next);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        height: MediaQuery.of(context).size.height * 0.74,
        decoration: const BoxDecoration(
          color: _sheetBackground,
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        child: Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4.5,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD0D8E5),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE3F2FD),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: _softBorderBlue),
                      ),
                      child: const Icon(
                        Icons.tune_rounded,
                        color: FlightBrandColors.primaryBlue,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Filters',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF212121),
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: _reset,
                      style: TextButton.styleFrom(
                        foregroundColor: FlightBrandColors.primaryBlue,
                        overlayColor: Colors.transparent,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        splashFactory: NoSplash.splashFactory,
                      ),
                      child: const Text(
                        'Reset',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                height: 1,
                color: _sheetDivider,
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sortSection(),
                      _priceSection(),
                      _section(
                        title: 'STOPS',
                        child: _choiceWrap(
                          options: _stopOptions,
                          selectedValues: _selectedStops,
                        ),
                      ),
                      _section(
                        title: 'DEPARTURE TIME',
                        child: _choiceWrap(
                          options: _timeSlots,
                          selectedValues: _selectedDepartureTimes,
                        ),
                      ),
                      _section(
                        title: 'ARRIVAL TIME',
                        child: _choiceWrap(
                          options: _timeSlots,
                          selectedValues: _selectedArrivalTimes,
                        ),
                      ),
                      _section(
                        title: 'AIRLINES',
                        child: _horizontalChoices(
                          options: _airlineOptions,
                          selectedValues: _selectedAirlines,
                        ),
                      ),
                      _section(
                        title: 'REFUND TYPE',
                        child: _choiceWrap(
                          options: _refundOptions,
                          selectedValues: _selectedRefundTypes,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: const Border(top: BorderSide(color: _sheetDivider)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 14,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _apply,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: FlightBrandColors.primaryBlue,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shadowColor: Colors.transparent,
                      overlayColor: Colors.white.withValues(alpha: 0.08),
                      minimumSize: const Size.fromHeight(50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Apply',
                      style:
                          TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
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
}

enum _AvailabilityBucket { available, few, lastFew, soldOut, disabled }

class _CalendarDayData {
  final int? seats;
  final bool isAvailable;
  final _AvailabilityBucket bucket;

  const _CalendarDayData({
    required this.seats,
    required this.isAvailable,
    required this.bucket,
  });

  _CalendarDayData copyWith({
    int? seats,
    bool? isAvailable,
    _AvailabilityBucket? bucket,
  }) {
    return _CalendarDayData(
      seats: seats ?? this.seats,
      isAvailable: isAvailable ?? this.isAvailable,
      bucket: bucket ?? this.bucket,
    );
  }
}

class _AvailabilityLegendDot extends StatelessWidget {
  final String label;
  final _AvailabilityBucket bucket;

  const _AvailabilityLegendDot({required this.label, required this.bucket});

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (bucket) {
      case _AvailabilityBucket.available:
        color = const Color(0xFF4CAF50);
        break;
      case _AvailabilityBucket.few:
        color = const Color(0xFFFF9800);
        break;
      case _AvailabilityBucket.lastFew:
        color = const Color(0xFFF44336);
        break;
      case _AvailabilityBucket.soldOut:
        color = const Color(0xFF6E7786);
        break;
      case _AvailabilityBucket.disabled:
        color = const Color(0xFF8B96A8);
        break;
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: Colors.blueGrey.shade700,
          ),
        ),
      ],
    );
  }
}

class _FlightDateCalendarSheet extends StatefulWidget {
  final DateTime initialSelectedDate;
  final DateTime minimumDate;
  final DateTime maximumDate;
  final Map<DateTime, _CalendarDayData> Function(DateTime month)
      monthDataBuilder;
  final String Function(int month) monthLabelBuilder;
  final String Function(_AvailabilityBucket bucket) statusLabelBuilder;
  final DateTime? lowestFareDate;
  final int? lowestFarePrice;

  const _FlightDateCalendarSheet({
    required this.initialSelectedDate,
    required this.minimumDate,
    required this.maximumDate,
    required this.monthDataBuilder,
    required this.monthLabelBuilder,
    required this.statusLabelBuilder,
    required this.lowestFareDate,
    required this.lowestFarePrice,
  });

  @override
  State<_FlightDateCalendarSheet> createState() =>
      _FlightDateCalendarSheetState();
}

class _FlightDateCalendarSheetState extends State<_FlightDateCalendarSheet> {
  late DateTime _visibleMonth;
  late DateTime _draftSelectedDate;

  @override
  void initState() {
    super.initState();
    _draftSelectedDate = DateTime(
      widget.initialSelectedDate.year,
      widget.initialSelectedDate.month,
      widget.initialSelectedDate.day,
    );
    _visibleMonth = DateTime(
      _draftSelectedDate.year,
      _draftSelectedDate.month,
      1,
    );
  }

  bool _isSameDate(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool _isInMonthRange(DateTime month) {
    final monthStart = DateTime(month.year, month.month, 1);
    final minMonth = DateTime(
      widget.minimumDate.year,
      widget.minimumDate.month,
      1,
    );
    final maxMonth = DateTime(
      widget.maximumDate.year,
      widget.maximumDate.month,
      1,
    );
    return !monthStart.isBefore(minMonth) && !monthStart.isAfter(maxMonth);
  }

  List<DateTime?> _calendarCells(DateTime month) {
    final first = DateTime(month.year, month.month, 1);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final leadingBlankDays = first.weekday - 1;
    final totalCells = ((leadingBlankDays + daysInMonth + 6) ~/ 7) * 7;
    final cells = List<DateTime?>.filled(totalCells, null);
    for (int i = 0; i < daysInMonth; i++) {
      cells[leadingBlankDays + i] = DateTime(month.year, month.month, i + 1);
    }
    return cells;
  }

  Color _bucketColor(_AvailabilityBucket bucket) {
    switch (bucket) {
      case _AvailabilityBucket.available:
        return const Color(0xFF4CAF50);
      case _AvailabilityBucket.few:
        return const Color(0xFFFF9800);
      case _AvailabilityBucket.lastFew:
        return const Color(0xFFF44336);
      case _AvailabilityBucket.soldOut:
        return const Color(0xFF6E7786);
      case _AvailabilityBucket.disabled:
        return const Color(0xFF8B96A8);
    }
  }

  String _formatFare(int value) {
    final raw = value.toString();
    final buffer = StringBuffer();
    int count = 0;
    for (int i = raw.length - 1; i >= 0; i--) {
      buffer.write(raw[i]);
      count++;
      if (count % 3 == 0 && i != 0) buffer.write(',');
    }
    return '\u20B9${buffer.toString().split('').reversed.join()}';
  }

  @override
  Widget build(BuildContext context) {
    const weekdayNames = <String>[
      'Mon',
      'Tue',
      'Wed',
      'Thu',
      'Fri',
      'Sat',
      'Sun',
    ];
    final monthData = widget.monthDataBuilder(_visibleMonth);
    final cells = _calendarCells(_visibleMonth);
    final canGoPrev = _isInMonthRange(
      DateTime(_visibleMonth.year, _visibleMonth.month - 1, 1),
    );
    final canGoNext = _isInMonthRange(
      DateTime(_visibleMonth.year, _visibleMonth.month + 1, 1),
    );
    final selectedData = monthData[_draftSelectedDate];
    final canSelect = !_draftSelectedDate.isBefore(widget.minimumDate) &&
        !_draftSelectedDate.isAfter(widget.maximumDate) &&
        (selectedData?.isAvailable ?? false);

    return SafeArea(
      child: Container(
        height: MediaQuery.of(context).size.height * 0.86,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
          child: Column(
            children: [
              Container(
                width: 42,
                height: 4.5,
                decoration: BoxDecoration(
                  color: const Color(0xFFD0D8E5),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  IconButton(
                    onPressed: canGoPrev
                        ? () => setState(() {
                              _visibleMonth = DateTime(
                                _visibleMonth.year,
                                _visibleMonth.month - 1,
                                1,
                              );
                            })
                        : null,
                    splashColor: Colors.transparent,
                    highlightColor: Colors.transparent,
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  Expanded(
                    child: Text(
                      '${widget.monthLabelBuilder(_visibleMonth.month)} ${_visibleMonth.year}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: canGoNext
                        ? () => setState(() {
                              _visibleMonth = DateTime(
                                _visibleMonth.year,
                                _visibleMonth.month + 1,
                                1,
                              );
                            })
                        : null,
                    splashColor: Colors.transparent,
                    highlightColor: Colors.transparent,
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
              if (widget.lowestFareDate != null &&
                  widget.lowestFarePrice != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    'Lowest fare: ${_formatFare(widget.lowestFarePrice!)} on ${widget.lowestFareDate!.day} ${widget.monthLabelBuilder(widget.lowestFareDate!.month)}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.blueGrey.shade700,
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              Row(
                children: weekdayNames
                    .map(
                      (day) => Expanded(
                        child: Center(
                          child: Text(
                            day,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Colors.blueGrey.shade700,
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.only(top: 2),
                  itemCount: cells.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    crossAxisSpacing: 6,
                    mainAxisSpacing: 6,
                    childAspectRatio: 0.78,
                  ),
                  itemBuilder: (context, index) {
                    final date = cells[index];
                    if (date == null) return const SizedBox.shrink();
                    final data = monthData[date];
                    final isEnabled = data != null &&
                        data.isAvailable &&
                        !date.isBefore(widget.minimumDate) &&
                        !date.isAfter(widget.maximumDate);
                    final isSelected = _isSameDate(_draftSelectedDate, date);
                    final isLowestFare = widget.lowestFareDate != null &&
                        _isSameDate(widget.lowestFareDate!, date);
                    final bucket = data?.bucket ?? _AvailabilityBucket.disabled;
                    final bucketColor = _bucketColor(bucket);
                    final bgColor = isSelected
                        ? Colors.white
                        : isEnabled
                            ? Colors.white
                            : const Color(0xFFF7FAFF);

                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: isEnabled
                          ? () => setState(() => _draftSelectedDate = date)
                          : null,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 140),
                        curve: Curves.easeOut,
                        padding: const EdgeInsets.fromLTRB(4, 6, 4, 5),
                        decoration: BoxDecoration(
                          color: bgColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isEnabled
                                ? (isSelected
                                    ? FlightBrandColors.primaryBlue
                                    : const Color(0xFFD5E8F8))
                                : const Color(0xFFE0E7F1),
                            width: isSelected ? 1.4 : 1,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: FlightBrandColors.primaryBlue
                                        .withValues(alpha: 0.08),
                                    blurRadius: 10,
                                    offset: const Offset(0, 3),
                                  ),
                                ]
                              : null,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (isLowestFare) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 1,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFF4DB),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: const Color(0xFFFF9800).withValues(
                                      alpha: 0.32,
                                    ),
                                  ),
                                ),
                                child: const Text(
                                  'Lowest',
                                  style: TextStyle(
                                    fontSize: 8,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFFFF9800),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 3),
                            ],
                            Text(
                              '${date.day}',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: isEnabled
                                    ? const Color(0xFF212121)
                                    : const Color(0xFF9AA5B6),
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              widget.statusLabelBuilder(bucket),
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: isEnabled
                                    ? bucketColor
                                    : const Color(0xFFA2ADBE),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _AvailabilityLegendDot(
                    label: 'Available',
                    bucket: _AvailabilityBucket.available,
                  ),
                  SizedBox(width: 12),
                  _AvailabilityLegendDot(
                    label: 'Few',
                    bucket: _AvailabilityBucket.few,
                  ),
                  SizedBox(width: 12),
                  _AvailabilityLegendDot(
                    label: 'Last',
                    bucket: _AvailabilityBucket.lastFew,
                  ),
                  SizedBox(width: 12),
                  _AvailabilityLegendDot(
                    label: 'Sold out',
                    bucket: _AvailabilityBucket.soldOut,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: canSelect
                      ? () => Navigator.pop(context, _draftSelectedDate)
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: FlightBrandColors.primaryBlue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shadowColor: Colors.transparent,
                    overlayColor: Colors.white.withValues(alpha: 0.08),
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Select Date',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

//1982
