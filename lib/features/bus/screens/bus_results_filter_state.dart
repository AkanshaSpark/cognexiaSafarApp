import 'package:flutter/material.dart';

enum BusSortBy { departure, duration, price }

enum BusSortOrder { asc, desc }

class BusResultsFilterState {
  final bool premiumOnly;
  final bool mTicketOnly;
  final Set<String> departureSlots;
  final Set<String> seatTypes;
  final Set<String> acTypes;
  final Set<String> operators;
  final Set<String> pickupPoints;
  final Set<String> dropPoints;
  final BusSortBy sortBy;
  final BusSortOrder sortOrder;

  const BusResultsFilterState({
    this.premiumOnly = false,
    this.mTicketOnly = false,
    this.departureSlots = const <String>{},
    this.seatTypes = const <String>{},
    this.acTypes = const <String>{},
    this.operators = const <String>{},
    this.pickupPoints = const <String>{},
    this.dropPoints = const <String>{},
    this.sortBy = BusSortBy.price,
    this.sortOrder = BusSortOrder.asc,
  });

  BusResultsFilterState copyWith({
    bool? premiumOnly,
    bool? mTicketOnly,
    Set<String>? departureSlots,
    Set<String>? seatTypes,
    Set<String>? acTypes,
    Set<String>? operators,
    Set<String>? pickupPoints,
    Set<String>? dropPoints,
    BusSortBy? sortBy,
    BusSortOrder? sortOrder,
  }) {
    return BusResultsFilterState(
      premiumOnly: premiumOnly ?? this.premiumOnly,
      mTicketOnly: mTicketOnly ?? this.mTicketOnly,
      departureSlots: departureSlots ?? this.departureSlots,
      seatTypes: seatTypes ?? this.seatTypes,
      acTypes: acTypes ?? this.acTypes,
      operators: operators ?? this.operators,
      pickupPoints: pickupPoints ?? this.pickupPoints,
      dropPoints: dropPoints ?? this.dropPoints,
      sortBy: sortBy ?? this.sortBy,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  BusResultsFilterState resetFilters() {
    return copyWith(
      premiumOnly: false,
      mTicketOnly: false,
      departureSlots: <String>{},
      seatTypes: <String>{},
      acTypes: <String>{},
      operators: <String>{},
      pickupPoints: <String>{},
      dropPoints: <String>{},
    );
  }

  static int departureMinutes(String hhmm) {
    final parts = hhmm.split(':');
    if (parts.length != 2) return 0;
    final h = int.tryParse(parts[0]) ?? 0;
    final m = int.tryParse(parts[1]) ?? 0;
    return (h * 60) + m;
  }

  static int durationMinutes(String duration) {
    final re = RegExp(r'(\d+)h\s*(\d+)m');
    final match = re.firstMatch(duration);
    if (match == null) return 0;
    final h = int.tryParse(match.group(1) ?? '0') ?? 0;
    final m = int.tryParse(match.group(2) ?? '0') ?? 0;
    return (h * 60) + m;
  }

  bool _slotMatch(String departure) {
    if (departureSlots.isEmpty) return true;
    final mins = departureMinutes(departure);
    final before11 = mins < 11 * 60;
    final between11And5 = mins >= 11 * 60 && mins < 17 * 60;
    final between5And9 = mins >= 17 * 60 && mins < 21 * 60;
    final after9 = mins >= 21 * 60;

    if (before11 && departureSlots.contains('Before 11 AM')) return true;
    if (between11And5 && departureSlots.contains('11 AM - 5 PM')) return true;
    if (between5And9 && departureSlots.contains('5 PM - 9 PM')) return true;
    if (after9 && departureSlots.contains('After 9 PM')) return true;
    return false;
  }

  bool matchesBus(Map<String, dynamic> bus) {
    final isPremium = bus['isPremium'] == true;
    final hasMTicket = bus['hasMTicket'] == true;
    final seatType = (bus['seatType'] ?? '').toString();
    final acType = (bus['acType'] ?? '').toString();
    final operator = (bus['name'] ?? '').toString();
    final pickup = (bus['pickupPoint'] ?? '').toString();
    final drop = (bus['dropPoint'] ?? '').toString();
    final departure = (bus['departure'] ?? '00:00').toString();

    if (premiumOnly && !isPremium) return false;
    if (mTicketOnly && !hasMTicket) return false;
    if (!_slotMatch(departure)) return false;
    if (seatTypes.isNotEmpty && !seatTypes.contains(seatType)) return false;
    if (acTypes.isNotEmpty && !acTypes.contains(acType)) return false;
    if (operators.isNotEmpty && !operators.contains(operator)) return false;
    if (pickupPoints.isNotEmpty && !pickupPoints.contains(pickup)) return false;
    if (dropPoints.isNotEmpty && !dropPoints.contains(drop)) return false;
    return true;
  }

  List<Map<String, dynamic>> applyAndSort(List<Map<String, dynamic>> input) {
    final result = input.where(matchesBus).toList();
    result.sort((a, b) {
      int compare;
      if (sortBy == BusSortBy.departure) {
        compare = departureMinutes(
          (a['departure'] ?? '00:00').toString(),
        ).compareTo(departureMinutes((b['departure'] ?? '00:00').toString()));
      } else if (sortBy == BusSortBy.duration) {
        compare = durationMinutes(
          (a['duration'] ?? '0h 0m').toString(),
        ).compareTo(durationMinutes((b['duration'] ?? '0h 0m').toString()));
      } else {
        compare = (a['price'] as int).compareTo(b['price'] as int);
      }
      return sortOrder == BusSortOrder.asc ? compare : -compare;
    });
    return result;
  }
}

Map<String, int> valueCounts(List<Map<String, dynamic>> buses, String key) {
  final map = <String, int>{};
  for (final bus in buses) {
    final value = (bus[key] ?? '').toString();
    if (value.isEmpty) continue;
    map[value] = (map[value] ?? 0) + 1;
  }
  return map;
}

String formatDateTab(DateTime date) {
  const days = <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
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
  final dayLabel = days[date.weekday - 1];
  final monthLabel = months[date.month - 1];
  return '$dayLabel, ${date.day} $monthLabel';
}

DateTime parseJourneyDate(String? raw) {
  if (raw == null || raw.trim().isEmpty) return DateTime.now();
  final cleaned = raw.trim();
  final parts = cleaned.split(' ');
  if (parts.length == 3) {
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
    final d = int.tryParse(parts[0]);
    final m = monthMap[parts[1]];
    final y = int.tryParse(parts[2]);
    if (d != null && m != null && y != null) {
      return DateTime(y, m, d);
    }
  }
  return DateTime.now();
}

Color chipColor({
  required bool selected,
  required Color primary,
}) {
  return selected ? primary : Colors.white;
}
