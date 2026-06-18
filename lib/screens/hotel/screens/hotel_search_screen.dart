// ============================================================
//  hotel_search_screen.dart
//  Search screen — city, dates, guests
// ============================================================

import 'package:flutter/material.dart';
import '../models/hotel_model.dart';
import 'hotel_list_screen.dart';

class HotelSearchScreen extends StatefulWidget {
  const HotelSearchScreen({super.key});

  @override
  State<HotelSearchScreen> createState() => _HotelSearchScreenState();
}

class _HotelSearchScreenState extends State<HotelSearchScreen> {
  final TextEditingController _cityController = TextEditingController();
  DateTime _checkIn = DateTime.now().add(const Duration(days: 1));
  DateTime _checkOut = DateTime.now().add(const Duration(days: 2));
  int _adults = 2;
  int _children = 0;
  int _rooms = 1;

  final List<String> _popularCities = [
    'Mumbai', 'Delhi', 'Bengaluru', 'Goa', 'Jaipur',
    'Chennai', 'Hyderabad', 'Kolkata', 'Udaipur', 'Agra',
  ];

  int get _nights => _checkOut.difference(_checkIn).inDays;

  String get _guestSummary {
    final parts = ['$_adults Adult${_adults > 1 ? 's' : ''}'];
    if (_children > 0) parts.add('$_children Child${_children > 1 ? 'ren' : ''}');
    parts.add('$_rooms Room${_rooms > 1 ? 's' : ''}');
    return parts.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF006CE4),
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.hotel, color: Colors.white, size: 28),
                      const SizedBox(width: 10),
                      const Text(
                        'Hotels',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Find your perfect stay',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 14),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Search Card
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    const SizedBox(height: 4),

                    // City Input
                    _SearchField(
                      label: 'City / Destination',
                      icon: Icons.location_on,
                      value: _cityController.text.isEmpty ? 'Where are you going?' : _cityController.text,
                      valueColor: _cityController.text.isEmpty ? Colors.grey : Colors.black,
                      onTap: () => _showCityPicker(),
                    ),
                    const SizedBox(height: 12),

                    // Dates Row
                    Row(
                      children: [
                        Expanded(
                          child: _SearchField(
                            label: 'Check-in',
                            icon: Icons.calendar_today,
                            value: _formatDate(_checkIn),
                            onTap: () => _pickDate(isCheckIn: true),
                          ),
                        ),
                        const SizedBox(width: 10),
                        // Nights badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF006CE4).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '$_nights\nNight${_nights > 1 ? 's' : ''}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFF006CE4),
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _SearchField(
                            label: 'Check-out',
                            icon: Icons.calendar_today_outlined,
                            value: _formatDate(_checkOut),
                            onTap: () => _pickDate(isCheckIn: false),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Guests
                    _SearchField(
                      label: 'Guests & Rooms',
                      icon: Icons.people,
                      value: _guestSummary,
                      onTap: () => _showGuestPicker(),
                    ),
                    const SizedBox(height: 24),

                    // Search Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _search,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF006CE4),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          elevation: 0,
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.search, size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Search Hotels',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Popular Cities
                    const Text(
                      'Popular Destinations',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF1A1A2E)),
                    ),
                    const SizedBox(height: 16),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 2.2,
                      ),
                      itemCount: _popularCities.length,
                      itemBuilder: (_, i) {
                        return GestureDetector(
                          onTap: () {
                            setState(() => _cityController.text = _popularCities[i]);
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFF006CE4).withValues(alpha: 0.07),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: const Color(0xFF006CE4).withValues(alpha: 0.2)),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              _popularCities[i],
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                                color: Color(0xFF006CE4),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _search() {
    if (_cityController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a city or destination')),
      );
      return;
    }
    final query = HotelSearchQuery(
      city: _cityController.text,
      checkIn: _checkIn,
      checkOut: _checkOut,
      adults: _adults,
      children: _children,
      rooms: _rooms,
    );
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => HotelListScreen(query: query)),
    );
  }

  Future<void> _pickDate({required bool isCheckIn}) async {
    final initial = isCheckIn ? _checkIn : _checkOut;
    final first = isCheckIn ? DateTime.now() : _checkIn.add(const Duration(days: 1));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: Color(0xFF006CE4)),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        if (isCheckIn) {
          _checkIn = picked;
          if (_checkOut.isBefore(_checkIn.add(const Duration(days: 1)))) {
            _checkOut = _checkIn.add(const Duration(days: 1));
          }
        } else {
          _checkOut = picked;
        }
      });
    }
  }

  void _showCityPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          maxChildSize: 0.9,
          minChildSize: 0.4,
          expand: false,
          builder: (_, scrollController) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Select Destination',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _cityController,
                    autofocus: true,
                    decoration: InputDecoration(
                      hintText: 'Search city...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFF006CE4), width: 2),
                      ),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 16),
                  const Text('Popular Cities',
                      style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey)),
                  const SizedBox(height: 10),
                  Expanded(
                    child: ListView.separated(
                      controller: scrollController,
                      itemCount: _popularCities.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (_, i) {
                        return ListTile(
                          leading: const Icon(Icons.location_city, color: Color(0xFF006CE4)),
                          title: Text(_popularCities[i]),
                          onTap: () {
                            setState(() => _cityController.text = _popularCities[i]);
                            Navigator.pop(context);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showGuestPicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => StatefulBuilder(builder: (ctx, setModalState) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Guests & Rooms',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 24),
              _GuestCounter(
                label: 'Adults',
                sublabel: '12 years and above',
                value: _adults,
                min: 1,
                onChanged: (v) => setModalState(() => setState(() => _adults = v)),
              ),
              const Divider(),
              _GuestCounter(
                label: 'Children',
                sublabel: '0 - 11 years',
                value: _children,
                min: 0,
                onChanged: (v) => setModalState(() => setState(() => _children = v)),
              ),
              const Divider(),
              _GuestCounter(
                label: 'Rooms',
                sublabel: '',
                value: _rooms,
                min: 1,
                onChanged: (v) => setModalState(() => setState(() => _rooms = v)),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF006CE4),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Done', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${date.day} ${months[date.month]}, ${date.year}';
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }
}

// ---- Guest Counter Widget ----
class _GuestCounter extends StatelessWidget {
  final String label;
  final String sublabel;
  final int value;
  final int min;
  final Function(int) onChanged;

  const _GuestCounter({
    required this.label,
    required this.sublabel,
    required this.value,
    required this.min,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                if (sublabel.isNotEmpty)
                  Text(sublabel, style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
              ],
            ),
          ),
          Row(
            children: [
              _CounterButton(
                icon: Icons.remove,
                onTap: value > min ? () => onChanged(value - 1) : null,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  '$value',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
              ),
              _CounterButton(
                icon: Icons.add,
                onTap: value < 10 ? () => onChanged(value + 1) : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CounterButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _CounterButton({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: onTap != null ? const Color(0xFF006CE4).withValues(alpha: 0.1) : Colors.grey.shade100,
          shape: BoxShape.circle,
          border: Border.all(
            color: onTap != null ? const Color(0xFF006CE4) : Colors.grey.shade300,
          ),
        ),
        child: Icon(
          icon,
          size: 18,
          color: onTap != null ? const Color(0xFF006CE4) : Colors.grey,
        ),
      ),
    );
  }
}

// ---- Reusable Search Field ----
class _SearchField extends StatelessWidget {
  final String label;
  final IconData icon;
  final String value;
  final Color? valueColor;
  final VoidCallback onTap;

  const _SearchField({
    required this.label,
    required this.icon,
    required this.value,
    this.valueColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF006CE4), size: 20),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: 11, color: Colors.grey.shade500, fontWeight: FontWeight.w500)),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: valueColor ?? const Color(0xFF1A1A2E),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
