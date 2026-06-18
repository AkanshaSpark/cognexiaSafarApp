import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'bus_confirm_boarding_point_screen.dart';
import 'bus_phase3_flow_state.dart';

class BusSeatSelectionScreen extends StatefulWidget {
  final BusPhase3FlowState? initialState;

  const BusSeatSelectionScreen({super.key, this.initialState});

  @override
  State<BusSeatSelectionScreen> createState() => _BusSeatSelectionScreenState();
}

class _BusSeatSelectionScreenState extends State<BusSeatSelectionScreen> {
  static const Color _pageBg = Color(0xFFF5F6F8);
  static const Color _cardBg = Color(0xFFFFFFFF);
  static const Color _divider = Color(0xFFE6E6E6);
  static const String _lowerDeck = 'Lower Deck';
  static const String _upperDeck = 'Upper Deck';
  static const String _singleDeck = 'Deck';

  late BusPhase3FlowState _flowState;
  bool _didInit = false;
  String _activeDeck = _singleDeck;
  final Set<String> _selectedSeatIds = <String>{};

  late final Map<String, List<_SeatItem>> _deckSeats;
  final Map<String, _SeatItem> _seatById = <String, _SeatItem>{};

  void _initializeState() {
    if (_didInit) return;
    _didInit = true;

    final routeArgs = ModalRoute.of(context)?.settings.arguments;
    if (widget.initialState != null) {
      _flowState = widget.initialState!;
    } else if (routeArgs is BusPhase3FlowState) {
      _flowState = routeArgs;
    } else if (routeArgs is Map<String, dynamic>) {
      final seats = int.tryParse((routeArgs['seatCount'] ?? 1).toString()) ?? 1;
      final from = (routeArgs['originName'] ?? 'Origin').toString();
      final to = (routeArgs['destinationName'] ?? 'Destination').toString();
      final date = (routeArgs['journeyDate'] ?? '').toString();
      _flowState = BusPhase3FlowState(
        origin: from,
        destination: to,
        journeyDate: date,
        requiredSeats: seats.clamp(1, 6),
        busName: (routeArgs['name'] ?? 'Bus Service').toString(),
        busType: (routeArgs['type'] ?? 'Regular').toString(),
        pricePerSeat: int.tryParse((routeArgs['price'] ?? 500).toString()) ?? 500,
        supportsDeck: routeArgs['supportsDeck'] == true,
      );
    } else {
      _flowState = const BusPhase3FlowState(
        origin: 'Origin',
        destination: 'Destination',
        journeyDate: '',
        requiredSeats: 1,
        busName: 'Bus Service',
        busType: 'Regular',
        pricePerSeat: 500,
        supportsDeck: false,
      );
    }

    _selectedSeatIds
      ..clear()
      ..addAll(_flowState.selectedSeatIds);

    _deckSeats = _buildSeatMaps(_flowState.supportsDeck);
    for (final deck in _deckSeats.values) {
      for (final seat in deck) {
        _seatById[seat.id] = seat;
      }
    }
    _activeDeck = _flowState.supportsDeck ? _lowerDeck : _singleDeck;
  }

  Map<String, List<_SeatItem>> _buildSeatMaps(bool supportsDeck) {
    List<_SeatItem> seatTemplate(String prefix) {
      final list = <_SeatItem>[];
      for (int i = 1; i <= 24; i++) {
        final id = '$prefix-$i';
        final booked = i % 7 == 0;
        final ladies = i % 5 == 0;
        list.add(
          _SeatItem(
            id: id,
            label: '$i',
            isBooked: booked,
            isLadies: !booked && ladies,
          ),
        );
      }
      return list;
    }

    if (!supportsDeck) {
      return <String, List<_SeatItem>>{
        _singleDeck: seatTemplate('S'),
      };
    }
    return <String, List<_SeatItem>>{
      _lowerDeck: seatTemplate('L'),
      _upperDeck: seatTemplate('U'),
    };
  }

  int get _requiredSeats => _flowState.requiredSeats;

  int get _totalAmount => _selectedSeatIds.length * _flowState.pricePerSeat;

  List<String> get _selectedSeatLabels {
    final labels = _selectedSeatIds.map((id) {
      final seat = _seatById[id];
      if (seat == null) return id;
      return '${id.startsWith('U-') ? 'U' : id.startsWith('L-') ? 'L' : 'S'}${seat.label}';
    }).toList();
    labels.sort();
    return labels;
  }

  void _toggleSeat(_SeatItem seat) {
    if (seat.isBooked) return;
    final selected = _selectedSeatIds.contains(seat.id);
    if (selected) {
      setState(() => _selectedSeatIds.remove(seat.id));
      return;
    }
    if (_selectedSeatIds.length >= _requiredSeats) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('You can select only $_requiredSeats seat(s)'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    setState(() => _selectedSeatIds.add(seat.id));
  }

  Color _seatColor(_SeatItem seat) {
    if (_selectedSeatIds.contains(seat.id)) return AppTheme.primaryColor;
    if (seat.isBooked) return Colors.grey.shade400;
    if (seat.isLadies) return Colors.pink.shade200;
    return Colors.white;
  }

  bool get _canProceed => _selectedSeatIds.length == _requiredSeats;

  @override
  Widget build(BuildContext context) {
    _initializeState();
    final activeList = _deckSeats[_activeDeck] ?? <_SeatItem>[];

    return Scaffold(
      backgroundColor: _pageBg,
      appBar: AppBar(
        title: Text(
          'Pick $_requiredSeats Seat',
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: _cardBg,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _legendRow(),
                if (_flowState.supportsDeck) ...[
                  const SizedBox(height: 12),
                  _deckSelector(),
                ],
              ],
            ),
          ),
          const Divider(height: 1, color: _divider),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1,
              ),
              itemCount: activeList.length,
              itemBuilder: (context, index) {
                final seat = activeList[index];
                final selected = _selectedSeatIds.contains(seat.id);
                return InkWell(
                  onTap: seat.isBooked ? null : () => _toggleSeat(seat),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    decoration: BoxDecoration(
                      color: _seatColor(seat),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: _divider),
                    ),
                    child: Center(
                      child: Text(
                        seat.label,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: selected ? Colors.white : Colors.black87,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        color: _cardBg,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Seats: ${_selectedSeatLabels.isEmpty ? '-' : _selectedSeatLabels.join(', ')}',
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
              ),
              const SizedBox(height: 4),
              Text(
                'Rs ${_flowState.pricePerSeat} per seat   |   Total: Rs $_totalAmount',
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Cancellation charges may apply.',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      showDialog<void>(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text('Cancellation Policy'),
                          content: const Text(
                            'Refund depends on operator policy and cancellation time.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('OK'),
                            ),
                          ],
                        ),
                      );
                    },
                    child: const Text(
                      'View Policy',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _canProceed
                      ? () {
                          final next = _flowState.copyWith(
                            selectedSeatIds: <String>{..._selectedSeatIds},
                          );
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  BusConfirmBoardingPointScreen(flowState: next),
                            ),
                          );
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'PROCEED',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _legendRow() {
    Widget item(String label, Color color) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: _divider),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
          ),
        ],
      );
    }

    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: [
        item('Available', Colors.white),
        item('Booked', Colors.grey.shade400),
        item('Ladies', Colors.pink.shade200),
        item('Selected', AppTheme.primaryColor),
      ],
    );
  }

  Widget _deckSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _divider),
      ),
      child: DropdownButton<String>(
        value: _activeDeck,
        underline: const SizedBox.shrink(),
        isExpanded: true,
        items: const [
          DropdownMenuItem(value: _lowerDeck, child: Text('Lower Deck')),
          DropdownMenuItem(value: _upperDeck, child: Text('Upper Deck')),
        ],
        onChanged: (value) {
          if (value != null) setState(() => _activeDeck = value);
        },
      ),
    );
  }
}

class _SeatItem {
  final String id;
  final String label;
  final bool isBooked;
  final bool isLadies;

  const _SeatItem({
    required this.id,
    required this.label,
    required this.isBooked,
    required this.isLadies,
  });
}
