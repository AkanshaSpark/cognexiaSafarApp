import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'bus_phase3_flow_state.dart';
import 'bus_results_filter_screen.dart';
import 'bus_results_filter_state.dart';
import 'bus_seat_selection_screen.dart';

class BusListScreen extends StatefulWidget {
  const BusListScreen({super.key});

  @override
  State<BusListScreen> createState() => _BusListScreenState();
}

class _BusListScreenState extends State<BusListScreen> {
  static const Color _pageBg = Color(0xFFF5F6F8);
  static const Color _cardBg = Color(0xFFFFFFFF);
  static const Color _divider = Color(0xFFE6E6E6);

  bool _didInit = false;
  late Map<String, dynamic> _args;
  late DateTime _baseDate;
  late List<DateTime> _dateTabs;
  int _selectedDateIndex = 1;

  BusResultsFilterState _appliedFilter = const BusResultsFilterState();
  List<Map<String, dynamic>> _baseBuses = <Map<String, dynamic>>[];

  String _argString(String key, {String fallback = ''}) {
    final value = _args[key];
    if (value == null) return fallback;
    final text = value.toString().trim();
    return text.isEmpty ? fallback : text;
  }

  int _argInt(String key, {int fallback = 1}) {
    final value = _args[key];
    if (value == null) return fallback;
    return int.tryParse(value.toString()) ?? fallback;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didInit) return;
    _didInit = true;
    _args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ?? {};
    _baseDate = parseJourneyDate(_argString('journeyDate'));
    _dateTabs = <DateTime>[
      _baseDate.subtract(const Duration(days: 1)),
      _baseDate,
      _baseDate.add(const Duration(days: 1)),
    ];
    _baseBuses = _mockBuses();
    if ((_args['premiumOnly'] ?? false) == true) {
      _appliedFilter = _appliedFilter.copyWith(premiumOnly: true);
    }
  }

  List<Map<String, dynamic>> _mockBuses() {
    final origin = _argString('originName', fallback: 'Mumbai');
    final destination = _argString('destinationName', fallback: 'Pune');
    return <Map<String, dynamic>>[
      {
        'name': 'Shivneri Travels',
        'type': 'AC Sleeper',
        'departure': '06:15',
        'arrival': '10:30',
        'duration': '4h 15m',
        'price': 899,
        'isPremium': false,
        'hasMTicket': true,
        'seatType': 'Sleeper',
        'acType': 'Air-Conditioned',
        'pickupPoint': '$origin Central',
        'dropPoint': '$destination Main Stop',
        'supportsDeck': false,
      },
      {
        'name': 'VRL Travels',
        'type': 'Non-AC Seater',
        'departure': '12:30',
        'arrival': '17:10',
        'duration': '4h 40m',
        'price': 620,
        'isPremium': false,
        'hasMTicket': false,
        'seatType': 'Seater',
        'acType': 'Non Air-Conditioned',
        'pickupPoint': '$origin Market',
        'dropPoint': '$destination Bypass',
        'supportsDeck': false,
      },
      {
        'name': 'Orange Premium',
        'type': 'AC Seater',
        'departure': '18:45',
        'arrival': '22:30',
        'duration': '3h 45m',
        'price': 1249,
        'isPremium': true,
        'hasMTicket': true,
        'seatType': 'Seater',
        'acType': 'Air-Conditioned',
        'pickupPoint': '$origin West',
        'dropPoint': '$destination Main Stop',
        'supportsDeck': true,
      },
      {
        'name': 'InterCity Express',
        'type': 'AC Sleeper',
        'departure': '22:15',
        'arrival': '03:10',
        'duration': '4h 55m',
        'price': 1099,
        'isPremium': true,
        'hasMTicket': true,
        'seatType': 'Sleeper',
        'acType': 'Air-Conditioned',
        'pickupPoint': '$origin Central',
        'dropPoint': '$destination East Point',
        'supportsDeck': true,
      },
      {
        'name': 'StateLine',
        'type': 'Non-AC Sleeper',
        'departure': '09:20',
        'arrival': '14:40',
        'duration': '5h 20m',
        'price': 540,
        'isPremium': false,
        'hasMTicket': false,
        'seatType': 'Sleeper',
        'acType': 'Non Air-Conditioned',
        'pickupPoint': '$origin Market',
        'dropPoint': '$destination East Point',
        'supportsDeck': false,
      },
    ];
  }

  List<Map<String, dynamic>> get _dateAdjustedBuses {
    final offset = _selectedDateIndex - 1;
    return _baseBuses.map((bus) {
      final adjustedPrice = (bus['price'] as int) + (offset * 70);
      return <String, dynamic>{...bus, 'price': adjustedPrice.clamp(350, 5000)};
    }).toList();
  }

  List<Map<String, dynamic>> get _displayBuses {
    return _appliedFilter.applyAndSort(_dateAdjustedBuses);
  }

  String get _routeText {
    final origin = _argString('originName', fallback: 'Origin');
    final destination = _argString('destinationName', fallback: 'Destination');
    return '$origin -> $destination';
  }

  String get _seatSubtitle {
    final seats = _argInt('seatCount', fallback: 1).clamp(1, 6);
    return '$seats ${seats == 1 ? 'Seat' : 'Seats'}';
  }

  void _toggleQuickAc() {
    final selected = _appliedFilter.acTypes.contains('Air-Conditioned');
    final updated = <String>{..._appliedFilter.acTypes};
    if (selected) {
      updated.remove('Air-Conditioned');
    } else {
      updated.add('Air-Conditioned');
    }
    setState(() => _appliedFilter = _appliedFilter.copyWith(acTypes: updated));
  }

  void _toggleQuickSleeper() {
    final selected = _appliedFilter.seatTypes.contains('Sleeper');
    final updated = <String>{..._appliedFilter.seatTypes};
    if (selected) {
      updated.remove('Sleeper');
    } else {
      updated.add('Sleeper');
    }
    setState(() => _appliedFilter = _appliedFilter.copyWith(seatTypes: updated));
  }

  void _toggleQuickPremium() {
    setState(
      () => _appliedFilter = _appliedFilter.copyWith(
        premiumOnly: !_appliedFilter.premiumOnly,
      ),
    );
  }

  void _changeSort(BusSortBy sortBy) {
    if (_appliedFilter.sortBy == sortBy) {
      setState(() {
        _appliedFilter = _appliedFilter.copyWith(
          sortOrder: _appliedFilter.sortOrder == BusSortOrder.asc
              ? BusSortOrder.desc
              : BusSortOrder.asc,
        );
      });
      return;
    }
    setState(
      () => _appliedFilter = _appliedFilter.copyWith(
        sortBy: sortBy,
        sortOrder: BusSortOrder.asc,
      ),
    );
  }

  Future<void> _openFilterScreen() async {
    final result = await Navigator.push<BusResultsFilterState>(
      context,
      MaterialPageRoute(
        builder: (_) => BusResultsFilterScreen(
          allBuses: _dateAdjustedBuses,
          appliedFilter: _appliedFilter,
        ),
      ),
    );
    if (result != null && mounted) {
      setState(() => _appliedFilter = result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final list = _displayBuses;
    return Scaffold(
      backgroundColor: _pageBg,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _routeText,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              _seatSubtitle,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _openFilterScreen,
            icon: const Icon(Icons.filter_alt_outlined),
            tooltip: 'Filter',
          ),
        ],
      ),
      body: Column(
        children: [
          _buildDateTabs(),
          _buildSortRow(),
          Expanded(child: _buildList(list)),
        ],
      ),
      bottomNavigationBar: _buildQuickFilterBar(),
    );
  }

  Widget _buildDateTabs() {
    return Container(
      color: _cardBg,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      child: Row(
        children: List.generate(_dateTabs.length, (index) {
          final selected = _selectedDateIndex == index;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => setState(() => _selectedDateIndex = index),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                  decoration: BoxDecoration(
                    color: selected ? AppTheme.primaryColor : Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: selected ? AppTheme.primaryColor : _divider,
                    ),
                  ),
                  child: Text(
                    formatDateTab(_dateTabs[index]),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: selected ? Colors.white : Colors.black87,
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildSortRow() {
    Widget sortCell(String title, BusSortBy sortBy) {
      final selected = _appliedFilter.sortBy == sortBy;
      final asc = _appliedFilter.sortOrder == BusSortOrder.asc;
      final showArrow = selected;
      return Expanded(
        child: InkWell(
          onTap: () => _changeSort(sortBy),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    color: selected ? AppTheme.primaryColor : Colors.black87,
                  ),
                ),
                if (showArrow) ...[
                  const SizedBox(width: 4),
                  Icon(
                    asc ? Icons.arrow_upward : Icons.arrow_downward,
                    size: 14,
                    color: AppTheme.primaryColor,
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      color: _cardBg,
      child: Column(
        children: [
          const Divider(height: 1, color: _divider),
          Row(
            children: [
              sortCell('Departure', BusSortBy.departure),
              sortCell('Duration', BusSortBy.duration),
              sortCell('Price', BusSortBy.price),
            ],
          ),
          const Divider(height: 1, color: _divider),
        ],
      ),
    );
  }

  Widget _buildList(List<Map<String, dynamic>> list) {
    if (list.isEmpty) {
      return const Center(
        child: Text(
          'No buses found for selected filters',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
      itemCount: list.length,
      itemBuilder: (context, index) => _busCard(list[index]),
    );
  }

  Widget _busCard(Map<String, dynamic> bus) {
    final state = BusPhase3FlowState(
      origin: _argString('originName', fallback: 'Origin'),
      destination: _argString('destinationName', fallback: 'Destination'),
      journeyDate: formatDateTab(_dateTabs[_selectedDateIndex]),
      requiredSeats: _argInt('seatCount', fallback: 1).clamp(1, 6),
      busName: bus['name'].toString(),
      busType: bus['type'].toString(),
      pricePerSeat: bus['price'] as int,
      supportsDeck: bus['supportsDeck'] == true,
      boardingPoints: <Map<String, String>>[
        {
          'id': 'B1',
          'name': bus['pickupPoint'].toString(),
          'address': '${bus['pickupPoint']} Gate 1',
          'time': bus['departure'].toString(),
        },
        {
          'id': 'B2',
          'name': '${_argString('originName', fallback: 'Origin')} East Hub',
          'address':
              '${_argString('originName', fallback: 'Origin')} Highway Pickup',
          'time': '15 mins before',
        },
      ],
      droppingPoints: <Map<String, String>>[
        {
          'id': 'D1',
          'name': bus['dropPoint'].toString(),
          'address': '${bus['dropPoint']} Main Exit',
          'time': bus['arrival'].toString(),
        },
        {
          'id': 'D2',
          'name':
              '${_argString('destinationName', fallback: 'Destination')} Central',
          'address':
              '${_argString('destinationName', fallback: 'Destination')} Bus Terminal',
          'time': '10 mins after',
        },
      ],
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BusSeatSelectionScreen(initialState: state),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${bus['departure']} - ${bus['arrival']}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        bus['duration'].toString(),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        bus['name'].toString(),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        bus['type'].toString(),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (bus['isPremium'] == true)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'Premium',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Rs ${bus['price']}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'View Details',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickFilterBar() {
    final acSelected = _appliedFilter.acTypes.contains('Air-Conditioned');
    final sleeperSelected = _appliedFilter.seatTypes.contains('Sleeper');
    final premiumSelected = _appliedFilter.premiumOnly;

    Widget chip({
      required String label,
      required bool selected,
      required VoidCallback onTap,
    }) {
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: selected ? AppTheme.primaryColor : Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: selected ? AppTheme.primaryColor : _divider,
                ),
              ),
              child: Center(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: selected ? Colors.white : Colors.black87,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      color: _cardBg,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 16),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            chip(label: 'AC', selected: acSelected, onTap: _toggleQuickAc),
            chip(
              label: 'Sleeper',
              selected: sleeperSelected,
              onTap: _toggleQuickSleeper,
            ),
            chip(
              label: 'Premium',
              selected: premiumSelected,
              onTap: _toggleQuickPremium,
            ),
          ],
        ),
      ),
    );
  }
}
