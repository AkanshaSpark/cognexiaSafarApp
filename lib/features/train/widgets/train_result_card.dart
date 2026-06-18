import 'package:flutter/material.dart';
import 'package:cognexiai_safar/features/train/models/train_fare_option.dart';
import 'package:cognexiai_safar/features/train/models/train_model.dart';
import 'package:cognexiai_safar/features/train/models/train_search_query.dart';
import 'package:cognexiai_safar/features/train/screens/train_booking_screen.dart';

const _kOrange = Color(0xFFFF8C42);
const _kOrangeSoft = Color(0xFFFFF1E8);
const _kGreen = Color(0xFF2E7D32);
const _kGreenSoft = Color(0xFFE8F5E9);

// ── All classes — reordered: SL, 2S first, then 3A, 2A, 1A, then CC, 3E, EC ─
// ← CHANGED: was ['1A', '2A', '3A', '3E', 'CC', 'SL', '2S', 'EC']
const _kAllClasses = ['SL', '2S', '3A', '2A', '1A', 'CC', '3E', 'EC'];

// ── Availability status ───────────────────────────────────────────────────────
enum _AvailStatus { available, waitlist, notAvailable, noService }

extension _AvailStatusExt on _AvailStatus {
  Color get color {
    switch (this) {
      case _AvailStatus.available:
        return const Color(0xFF2E7D32);
      case _AvailStatus.waitlist:
        return const Color(0xFFF57C00);
      case _AvailStatus.notAvailable:
        return const Color(0xFFC62828);
      case _AvailStatus.noService:
        return const Color(0xFFBDBDBD);
    }
  }

  String get badgeText {
    switch (this) {
      case _AvailStatus.available:
        return 'AVL';
      case _AvailStatus.waitlist:
        return 'WL';
      case _AvailStatus.notAvailable:
        return 'NA';
      case _AvailStatus.noService:
        return 'N/A';
    }
  }

  String label(int seed) {
    switch (this) {
      case _AvailStatus.available:
        return 'AVL ${10 + (seed % 40)}';
      case _AvailStatus.waitlist:
        return 'WL ${1 + (seed % 20)}';
      case _AvailStatus.notAvailable:
        return 'NA';
      case _AvailStatus.noService:
        return 'N/A';
    }
  }
}

_AvailStatus _mockClassAvail(String classCode, int quota, int seed) {
  const noServiceMap = {
    '1A': [2, 5, 7],
    'EC': [0, 1, 3, 5, 6, 7],
    '3E': [0, 2, 4, 6],
  };
  if (noServiceMap[classCode]?.contains(seed % 8) == true) {
    return _AvailStatus.noService;
  }
  final combined =
      (seed * 13 + classCode.codeUnits.first * 7 + quota * 3) % 10;
  if (combined < 5) return _AvailStatus.available;
  if (combined < 7) return _AvailStatus.waitlist;
  if (combined < 9) return _AvailStatus.notAvailable;
  return _AvailStatus.noService;
}

// ── Quota for inline panel ────────────────────────────────────────────────────
enum _InlineQuota { general, tatkal, seniorCitizen }

extension _InlineQuotaExt on _InlineQuota {
  String get label {
    switch (this) {
      case _InlineQuota.general:
        return 'General';
      case _InlineQuota.tatkal:
        return 'Tatkal';
      case _InlineQuota.seniorCitizen:
        return 'Senior citizen';
    }
  }

  IconData get icon {
    switch (this) {
      case _InlineQuota.general:
        return Icons.train_outlined;
      case _InlineQuota.tatkal:
        return Icons.flash_on_rounded;
      case _InlineQuota.seniorCitizen:
        return Icons.elderly_rounded;
    }
  }
}

// ── Day availability for inline panel ────────────────────────────────────────
enum _DayAvail { available, waitlist, notAvailable }

extension _DayAvailExt on _DayAvail {
  Color get color {
    switch (this) {
      case _DayAvail.available:
        return const Color(0xFF2E7D32);
      case _DayAvail.waitlist:
        return const Color(0xFFF57C00);
      case _DayAvail.notAvailable:
        return const Color(0xFFC62828);
    }
  }
}

_DayAvail _mockDayAvail(String cls, _InlineQuota quota, DateTime date) {
  final r =
      (date.day * 7 + cls.codeUnits.first * 3 + quota.index * 5) % 10;
  if (r < 4) return _DayAvail.available;
  if (r < 8) return _DayAvail.waitlist;
  return _DayAvail.notAvailable;
}

String _mockDayAvailLabel(String cls, _InlineQuota quota, DateTime date) {
  final avail = _mockDayAvail(cls, quota, date);
  final seed = date.day * 11 + cls.codeUnits.first;
  switch (avail) {
    case _DayAvail.available:
      return 'AVL ${10 + seed % 50}';
    case _DayAvail.waitlist:
      final wl = 1 + seed % 200;
      final type = quota == _InlineQuota.tatkal ? 'TQWL' : 'PQWL';
      return 'WL $wl\n$type';
    case _DayAvail.notAvailable:
      return 'Not Available';
  }
}

double _mockFareForQuota(double base, _InlineQuota quota) {
  switch (quota) {
    case _InlineQuota.general:
      return base;
    case _InlineQuota.tatkal:
      return (base * 1.30).roundToDouble();
    case _InlineQuota.seniorCitizen:
      return (base * 0.60).roundToDouble();
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// TrainResultCard
// ─────────────────────────────────────────────────────────────────────────────
class TrainResultCard extends StatefulWidget {
  const TrainResultCard({
    super.key,
    required this.train,
    required this.query,
  });

  final TrainModel train;
  final TrainSearchQuery query;

  @override
  State<TrainResultCard> createState() => _TrainResultCardState();
}

class _TrainResultCardState extends State<TrainResultCard> {
  String? _selectedClass;

  int get _seed => int.tryParse(widget.train.number) ?? 0;

  double _baseFare(String cls) {
    try {
      return widget.train.fareOptions
          .firstWhere((o) => o.classCode == cls)
          .baseFare
          .toDouble();
    } catch (_) {
      const mockFares = {
        '1A': 3500.0,
        '2A': 2000.0,
        '3A': 1400.0,
        '3E': 1100.0,
        'CC': 900.0,
        'SL': 600.0,
        '2S': 300.0,
        'EC': 1600.0,
      };
      return mockFares[cls] ?? 800.0;
    }
  }

  double _fare(String cls) => _baseFare(cls);

  void _onClassTap(String cls, _AvailStatus avail) {
    if (avail == _AvailStatus.noService) return;
    setState(() => _selectedClass = _selectedClass == cls ? null : cls);
  }

  void _navigateToBooking(String classCode, DateTime date) {
    TrainFareOption fare;
    try {
      fare = widget.train.fareOptions
          .firstWhere((o) => o.classCode == classCode);
    } catch (_) {
      fare = widget.train.fareOptions.isNotEmpty
          ? widget.train.fareOptions.first
          : TrainFareOption(
              classCode: classCode,
              baseFare: _baseFare(classCode),
              cateringCharge: 0,
              reservationCharge: 40,
              superfastCharge: 30,
              tax: 25,
              status: 'AVL',
              seatsLeft: 20,
            );
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TrainBookingScreen(
          query: widget.query.copyWith(travelDate: date),
          train: widget.train,
          selectedFare: fare,
          initialBoardingStation: widget.train.boardingStations.isNotEmpty
              ? widget.train.boardingStations.first
              : widget.train.fromStation,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _HoverCard(
      onTap: () {},
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Train name & number ───────────────────────────────────────
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: _kOrangeSoft,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  widget.train.number,
                  style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: _kOrange),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.train.name,
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A2340)),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7F2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(widget.train.type,
                    style: const TextStyle(
                        fontSize: 10, color: Color(0xFF6B7A99))),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // ── Time row ──────────────────────────────────────────────────
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.train.departureTime,
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A2340))),
                  Text(_shortStation(widget.train.fromStation),
                      style: const TextStyle(
                          fontSize: 10, color: Color(0xFF9AA4B5))),
                ],
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(widget.train.duration,
                        style: const TextStyle(
                            fontSize: 10, color: Color(0xFF9AA4B5)),
                        textAlign: TextAlign.center),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                            child: Container(
                                height: 1,
                                color: const Color(0xFFDDE6F8))),
                        const Icon(Icons.arrow_forward,
                            size: 12, color: Color(0xFF9AA4B5)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.train.direct ? 'Direct' : 'With change',
                      style: const TextStyle(
                          fontSize: 9, color: Color(0xFF9AA4B5)),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(widget.train.arrivalTime,
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A2340))),
                  Text(_shortStation(widget.train.toStation),
                      style: const TextStyle(
                          fontSize: 10, color: Color(0xFF9AA4B5))),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),

          // ── Running days ──────────────────────────────────────────────
          Wrap(
            spacing: 3,
            children: widget.train.runsDays.map((d) {
              final runs = d != '-';
              return Text(d,
                  style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: runs ? _kOrange : const Color(0xFFCDD8EE)));
            }).toList(),
          ),
          const SizedBox(height: 14),

          // ── Select Class label ────────────────────────────────────────
          const Text(
            'Select Class',
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF6B7A99)),
          ),
          const SizedBox(height: 10),

          // ── 8-Class Horizontal Slider ─────────────────────────────────
          _ClassSlider(
            key: const ValueKey(0),
            quota: 0,
            seed: _seed,
            selectedClass: _selectedClass,
            fareFn: _fare,
            onClassTap: _onClassTap,
          ),

          // ── Inline Availability Panel ─────────────────────────────────
          AnimatedSize(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            child: _selectedClass != null
                ? _InlineAvailPanel(
                    key: ValueKey(_selectedClass),
                    classCode: _selectedClass!,
                    baseFare: _baseFare(_selectedClass!),
                    travelDate: widget.query.travelDate,
                    onBook: (date) =>
                        _navigateToBooking(_selectedClass!, date),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  String _shortStation(String station) {
    final match = RegExp(r'\(([^)]+)\)').firstMatch(station);
    return match != null ? match.group(1)! : station;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 8-Class Horizontal Slider
// ─────────────────────────────────────────────────────────────────────────────
class _ClassSlider extends StatelessWidget {
  const _ClassSlider({
    super.key,
    required this.quota,
    required this.seed,
    required this.selectedClass,
    required this.fareFn,
    required this.onClassTap,
  });

  final int quota;
  final int seed;
  final String? selectedClass;
  final double Function(String cls) fareFn;
  final void Function(String cls, _AvailStatus avail) onClassTap;

  static const double _cardW = 76.0;
  static const double _cardH = 80.0; // ← CHANGED from 92.0 (reduced height)

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _cardH,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _kAllClasses.length,
        padding: EdgeInsets.zero,
        itemBuilder: (_, i) {
          final cls = _kAllClasses[i];
          final avail = _mockClassAvail(cls, quota, seed);
          final isSelected = selectedClass == cls;
          final isDisabled = avail == _AvailStatus.noService;
          final fare = fareFn(cls);

          final Color cardBg = isSelected
              ? _kOrange
              : isDisabled
                  ? const Color(0xFFF7F7F7)
                  : Colors.white;

          final Color borderColor = isSelected
              ? _kOrange
              : isDisabled
                  ? const Color(0xFFE0E0E0)
                  : const Color(0xFFE8E8E8);

          final Color classNameColor = isSelected
              ? Colors.white
              : isDisabled
                  ? const Color(0xFFBBBBBB)
                  : const Color(0xFF1A2340);

          final Color badgeBg = isSelected
              ? Colors.white.withOpacity(0.22)
              : isDisabled
                  ? const Color(0xFFEEEEEE)
                  : avail.color.withOpacity(0.10);

          final Color badgeText = isSelected
              ? Colors.white
              : isDisabled
                  ? const Color(0xFFBBBBBB)
                  : avail.color;

          return GestureDetector(
            onTap: isDisabled ? null : () => onClassTap(cls, avail),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: _cardW,
              margin: EdgeInsets.only(
                  right: i < _kAllClasses.length - 1 ? 8 : 0),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: borderColor, width: 1.4),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: _kOrange.withOpacity(0.28),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        )
                      ]
                    : [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 4,
                          offset: const Offset(0, 1),
                        )
                      ],
              ),
              // ← CHANGED: vertical padding reduced from 10 to 6
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // ── Class code ──────────────────────────────────────
                  Text(
                    cls,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.3,
                      color: classNameColor,
                    ),
                  ),
                  const SizedBox(height: 4), // ← CHANGED from 5

                  // ── Availability pill ───────────────────────────────
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 7, vertical: 2), // ← CHANGED vertical from 3
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      avail.label(seed + cls.codeUnits.first),
                      style: TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.w700,
                        color: badgeText,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(height: 4), // ← CHANGED from 5

                  // ── Fare ────────────────────────────────────────────
                  if (!isDisabled)
                    Text(
                      '₹${fare.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: isSelected
                            ? Colors.white.withOpacity(0.90)
                            : const Color(0xFF444444),
                      ),
                    )
                  else
                    Text(
                      'N/A',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFFBBBBBB),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Inline Availability Panel
// ─────────────────────────────────────────────────────────────────────────────
class _InlineAvailPanel extends StatefulWidget {
  const _InlineAvailPanel({
    super.key,
    required this.classCode,
    required this.baseFare,
    required this.travelDate,
    required this.onBook,
  });

  final String classCode;
  final double baseFare;
  final DateTime travelDate;
  final void Function(DateTime date) onBook;

  @override
  State<_InlineAvailPanel> createState() => _InlineAvailPanelState();
}

class _InlineAvailPanelState extends State<_InlineAvailPanel> {
  _InlineQuota _quota = _InlineQuota.general;

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  static const _weekdays = [
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'
  ];

  List<DateTime> get _dates {
    final base = DateTime(widget.travelDate.year, widget.travelDate.month,
        widget.travelDate.day);
    return List.generate(6, (i) => base.add(Duration(days: i)));
  }

  @override
  Widget build(BuildContext context) {
    final fare = _mockFareForQuota(widget.baseFare, _quota);
    final dates = _dates;

    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFFFFBF8),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFFFD9BF), width: 1.2),
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Quota tabs ────────────────────────────────────────────
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _InlineQuota.values.map((q) {
                  final active = _quota == q;
                  return GestureDetector(
                    onTap: () => setState(() => _quota = q),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        color: active ? _kOrange : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color:
                              active ? _kOrange : const Color(0xFFFFD9BF),
                          width: 1.3,
                        ),
                        boxShadow: active
                            ? [
                                BoxShadow(
                                  color: _kOrange.withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                )
                              ]
                            : [],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(q.icon,
                              size: 13,
                              color: active ? Colors.white : _kOrange),
                          const SizedBox(width: 5),
                          Text(q.label,
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: active
                                      ? Colors.white
                                      : const Color(0xFF3B3B3B))),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 12),

            // ── FCF opt-in banner ─────────────────────────────────────
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: _kGreenSoft,
                borderRadius: BorderRadius.circular(10),
                border:
                    Border.all(color: const Color(0xFF81C784), width: 1),
              ),
              child: Row(
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: _kGreen,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(Icons.shield_outlined,
                        color: Colors.white, size: 15),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Opt FCF & get 100% train fare refund',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1B5E20)),
                    ),
                  ),
                  Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: _kGreen,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(Icons.check,
                        color: Colors.white, size: 15),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            Text(
              '${_quota.label} Quota — ${widget.classCode}',
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A2340)),
            ),

            const SizedBox(height: 10),

            _DateAvailRow(
              date: dates.first,
              classCode: widget.classCode,
              quota: _quota,
              fare: fare,
              months: _months,
              weekdays: _weekdays,
              onBook: () => widget.onBook(dates.first),
            ),

            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Center(
                child: Text('Next Dates',
                    style:
                        TextStyle(fontSize: 12, color: Color(0xFF9AA4B5))),
              ),
            ),

            ...dates.skip(1).map((d) => Column(
                  children: [
                    _DateAvailRow(
                      date: d,
                      classCode: widget.classCode,
                      quota: _quota,
                      fare: fare,
                      months: _months,
                      weekdays: _weekdays,
                      onBook: () => widget.onBook(d),
                    ),
                    const Divider(height: 1, color: Color(0xFFEEEEEE)),
                  ],
                )),
          ],
        ),
      ),
    );
  }
}

// ── Single date availability row ──────────────────────────────────────────────
class _DateAvailRow extends StatelessWidget {
  const _DateAvailRow({
    required this.date,
    required this.classCode,
    required this.quota,
    required this.fare,
    required this.months,
    required this.weekdays,
    required this.onBook,
  });

  final DateTime date;
  final String classCode;
  final _InlineQuota quota;
  final double fare;
  final List<String> months;
  final List<String> weekdays;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    final avail = _mockDayAvail(classCode, quota, date);
    final availLabel = _mockDayAvailLabel(classCode, quota, date);
    final canBook = avail != _DayAvail.notAvailable;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          SizedBox(
            width: 68,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${date.day} ${months[date.month - 1]}',
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A2340)),
                ),
                Text(
                  weekdays[date.weekday - 1],
                  style: const TextStyle(
                      fontSize: 11, color: Color(0xFF9AA4B5)),
                ),
              ],
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  availLabel.split('\n').first,
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: avail.color),
                ),
                if (availLabel.contains('\n'))
                  Text(availLabel.split('\n').last,
                      style:
                          TextStyle(fontSize: 11, color: avail.color))
                else
                  Text(
                    avail == _DayAvail.available
                        ? 'Available'
                        : avail == _DayAvail.waitlist
                            ? 'Low Chance'
                            : 'Not Available',
                    style:
                        TextStyle(fontSize: 11, color: avail.color),
                  ),
              ],
            ),
          ),
          GestureDetector(
            onTap: canBook ? onBook : null,
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color:
                      canBook ? _kOrange : const Color(0xFFCCCCCC),
                  width: 1.5,
                ),
              ),
              child: Column(
                children: [
                  Text(
                    'Book',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: canBook
                            ? _kOrange
                            : const Color(0xFFAAAAAA)),
                  ),
                  Text(
                    '₹${fare.toStringAsFixed(0)}',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: canBook
                            ? _kOrange
                            : const Color(0xFFAAAAAA)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Hover Card wrapper
// ─────────────────────────────────────────────────────────────────────────────
class _HoverCard extends StatefulWidget {
  const _HoverCard({required this.child, required this.onTap});
  final Widget child;
  final VoidCallback onTap;

  @override
  State<_HoverCard> createState() => _HoverCardState();
}

class _HoverCardState extends State<_HoverCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: _hovered
              ? Border.all(
                  color: _kOrange.withOpacity(0.35), width: 1.2)
              : Border.all(
                  color: const Color(0xFFFFE0CC), width: 1),
          boxShadow: [
            BoxShadow(
              color: _hovered
                  ? _kOrange.withOpacity(0.1)
                  : const Color(0x0AFF8C42),
              blurRadius: _hovered ? 18 : 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: widget.child,
      ),
    );
  }
}