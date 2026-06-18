import 'package:flutter/material.dart';

import 'package:cognexiai_safar/features/train/models/train_model.dart';
import 'package:cognexiai_safar/features/train/models/train_search_query.dart';
import 'package:cognexiai_safar/features/train/services/train_service.dart';
import 'package:cognexiai_safar/features/train/widgets/train_result_card.dart';
// train_detail_screen import REMOVED — screen deleted

const _kOrange = Color(0xFFFF8C42);
const _kOrangeSoft = Color(0xFFFFF1E8);

// ── Date availability ─────────────────────────────────────────────────────────
enum _DateAvail { available, fewSeats, lastSeats, noData }

extension _DateAvailExt on _DateAvail {
  String get label {
    switch (this) {
      case _DateAvail.available:
        return 'Available';
      case _DateAvail.fewSeats:
        return 'Few seats';
      case _DateAvail.lastSeats:
        return 'Last seats';
      case _DateAvail.noData:
        return 'No data';
    }
  }

  Color get color {
    switch (this) {
      case _DateAvail.available:
        return const Color(0xFF2E7D32);
      case _DateAvail.fewSeats:
        return const Color(0xFFF57C00);
      case _DateAvail.lastSeats:
        return const Color(0xFFC62828);
      case _DateAvail.noData:
        return const Color(0xFF9AA4B5);
    }
  }
}

_DateAvail _mockAvail(DateTime d) {
  final t = DateTime.now();
  final today = DateTime(t.year, t.month, t.day);
  final dt = DateTime(d.year, d.month, d.day);
  if (dt.isBefore(today)) return _DateAvail.noData;
  final r = (d.day * 7 + d.month * 11) % 10;
  if (r < 4) return _DateAvail.available;
  if (r < 7) return _DateAvail.fewSeats;
  if (r < 9) return _DateAvail.lastSeats;
  return _DateAvail.noData;
}

// ── Sort ──────────────────────────────────────────────────────────────────────
enum SortOption { departureTime, arrivalTime, duration, fare }

extension SortLabel on SortOption {
  String get label {
    switch (this) {
      case SortOption.departureTime:
        return 'Departure Time';
      case SortOption.arrivalTime:
        return 'Arrival Time';
      case SortOption.duration:
        return 'Duration';
      case SortOption.fare:
        return 'Fare';
    }
  }
}

// ── Train type filter ─────────────────────────────────────────────────────────
enum _TrainType { all, express, superfast, shatabdi, rajdhani, duronto }

extension _TrainTypeExt on _TrainType {
  String get label {
    switch (this) {
      case _TrainType.all:
        return 'All';
      case _TrainType.express:
        return 'Express';
      case _TrainType.superfast:
        return 'Superfast';
      case _TrainType.shatabdi:
        return 'Shatabdi';
      case _TrainType.rajdhani:
        return 'Rajdhani';
      case _TrainType.duronto:
        return 'Duronto';
    }
  }
}

// ── Quota filter ──────────────────────────────────────────────────────────────
enum _QuotaFilter { general, tatkal, ladies, seniorCitizen }

extension _QuotaFilterExt on _QuotaFilter {
  String get label {
    switch (this) {
      case _QuotaFilter.general:
        return 'General';
      case _QuotaFilter.tatkal:
        return 'Tatkal';
      case _QuotaFilter.ladies:
        return 'Ladies';
      case _QuotaFilter.seniorCitizen:
        return 'Senior Citizen';
    }
  }
}

// ── Filter State ──────────────────────────────────────────────────────────────
class _FilterState {
  const _FilterState({
    this.selectedClasses = const {},
    this.selectedType = _TrainType.all,
    this.selectedQuota = _QuotaFilter.general,
  });

  final Set<String> selectedClasses;
  final _TrainType selectedType;
  final _QuotaFilter selectedQuota;

  _FilterState copyWith({
    Set<String>? selectedClasses,
    _TrainType? selectedType,
    _QuotaFilter? selectedQuota,
  }) =>
      _FilterState(
        selectedClasses: selectedClasses ?? this.selectedClasses,
        selectedType: selectedType ?? this.selectedType,
        selectedQuota: selectedQuota ?? this.selectedQuota,
      );

  bool get hasFilters =>
      selectedClasses.isNotEmpty || selectedType != _TrainType.all;

  int get filterCount {
    int c = selectedClasses.length;
    if (selectedType != _TrainType.all) c++;
    return c;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// TrainResultsScreen
// ─────────────────────────────────────────────────────────────────────────────
class TrainResultsScreen extends StatefulWidget {
  const TrainResultsScreen({super.key, required this.query});
  final TrainSearchQuery query;

  @override
  State<TrainResultsScreen> createState() => _TrainResultsScreenState();
}

class _TrainResultsScreenState extends State<TrainResultsScreen> {
  SortOption _sort = SortOption.departureTime;
  _FilterState _filter = const _FilterState();
  late DateTime _selectedDate;

  static const List<String> _allClasses = [
    '1A', '2A', '3A', '3E', 'CC', 'SL', '2S',
  ];

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.query.travelDate;
  }

  List<TrainModel> get _filteredSortedTrains {
    List<TrainModel> list = List.from(kMockTrains);
    if (_filter.selectedClasses.isNotEmpty) {
      list = list
          .where((t) =>
              t.classes.any((c) => _filter.selectedClasses.contains(c.code)))
          .toList();
    }
    switch (_sort) {
      case SortOption.departureTime:
        list.sort((a, b) => a.departureTime.compareTo(b.departureTime));
        break;
      case SortOption.arrivalTime:
        list.sort((a, b) => a.arrivalTime.compareTo(b.arrivalTime));
        break;
      case SortOption.duration:
        list.sort((a, b) => a.duration.compareTo(b.duration));
        break;
      case SortOption.fare:
        list.sort((a, b) {
          double mn(TrainModel m) => m.classes
              .where((c) => c.fare != null)
              .map((c) => c.fare!)
              .fold(99999.0, (p, f) => f < p ? f : p);
          return mn(a).compareTo(mn(b));
        });
        break;
    }
    return list;
  }

  void _openSort() => showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        builder: (_) => _SortSheet(
          current: _sort,
          onSelected: (s) => setState(() => _sort = s),
        ),
      );

  void _openFilter() => showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        builder: (_) => _FilterSheet(
          filter: _filter,
          allClasses: _allClasses,
          onApply: (f) => setState(() => _filter = f),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final trains = _filteredSortedTrains;
    return Scaffold(
      backgroundColor: const Color(0xFFFFF7F2),
      appBar: _buildAppBar(),
      body: Column(
        children: [
          // ── Date Strip ─────────────────────────────────────────────────
          _DateStrip(
            selectedDate: _selectedDate,
            onDateSelected: (d) => setState(() => _selectedDate = d),
          ),

          // ── Filter Chips Row ───────────────────────────────────────────
          _FilterChipsRow(
            sort: _sort,
            filter: _filter,
            onSortTap: _openSort,
            onFilterTap: _openFilter,
            onQuotaChanged: (q) =>
                setState(() => _filter = _filter.copyWith(selectedQuota: q)),
            onTypeChanged: (t) =>
                setState(() => _filter = _filter.copyWith(selectedType: t)),
          ),

          // ── Train List ─────────────────────────────────────────────────
          Expanded(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                    child: _PopularSearches(query: widget.query)),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 16, 14, 8),
                    child: Row(
                      children: [
                        const Text(
                          'Recommended Trains',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1A2340),
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: _kOrangeSoft,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${trains.length} trains',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: _kOrange,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                trains.isEmpty
                    ? const SliverToBoxAdapter(child: _EmptyState())
                    : SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (_, i) => TrainResultCard(
                            train: trains[i],
                            query: widget.query, // Pass query for inline booking
                          ),
                          childCount: trains.length,
                        ),
                      ),
                const SliverToBoxAdapter(child: SizedBox(height: 24)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() => AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87, size: 22),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${widget.query.fromStation}  →  ${widget.query.toStation}',
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A2340)),
            ),
            Text(
              _fmtDate(_selectedDate),
              style: const TextStyle(fontSize: 11, color: Color(0xFF9AA4B5)),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.receipt_long_outlined,
                size: 14, color: _kOrange),
            label: const Text('PNR',
                style: TextStyle(fontSize: 12, color: _kOrange)),
          ),
        ],
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// Filter Chips Row — Row 2 (Available/AC Only toggles) REMOVED
// ─────────────────────────────────────────────────────────────────────────────
class _FilterChipsRow extends StatelessWidget {
  const _FilterChipsRow({
    required this.sort,
    required this.filter,
    required this.onSortTap,
    required this.onFilterTap,
    required this.onQuotaChanged,
    required this.onTypeChanged,
  });

  final SortOption sort;
  final _FilterState filter;
  final VoidCallback onSortTap;
  final VoidCallback onFilterTap;
  final ValueChanged<_QuotaFilter> onQuotaChanged;
  final ValueChanged<_TrainType> onTypeChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Sort | AI Filters | Type | General | Classes ──
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                _FilterChip(
                  label: 'Sort',
                  icon: Icons.sort_rounded,
                  onTap: onSortTap,
                  isActive: sort != SortOption.departureTime,
                ),
                
                const SizedBox(width: 8),
                _DropdownChip<_TrainType>(
                  label: filter.selectedType == _TrainType.all
                      ? 'Type'
                      : filter.selectedType.label,
                  isActive: filter.selectedType != _TrainType.all,
                  items: _TrainType.values,
                  labelOf: (t) => t.label,
                  selected: filter.selectedType,
                  onSelected: onTypeChanged,
                ),
                const SizedBox(width: 8),
                _DropdownChip<_QuotaFilter>(
                  label: filter.selectedQuota.label,
                  isActive: filter.selectedQuota != _QuotaFilter.general,
                  items: _QuotaFilter.values,
                  labelOf: (q) => q.label,
                  selected: filter.selectedQuota,
                  onSelected: onQuotaChanged,
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: filter.selectedClasses.isEmpty
                      ? 'Classes'
                      : '${filter.selectedClasses.length} Class',
                  icon: Icons.event_seat_outlined,
                  onTap: () => showModalBottomSheet(
                    context: context,
                    backgroundColor: Colors.transparent,
                    isScrollControlled: true,
                    builder: (_) => _ClassPickerSheet(
                      selected: filter.selectedClasses,
                      onApply: (classes) {},
                    ),
                  ),
                  isActive: filter.selectedClasses.isNotEmpty,
                ),
                if (filter.hasFilters) ...[
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () {},
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF1E8),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: _kOrange),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.close, size: 12, color: _kOrange),
                          const SizedBox(width: 4),
                          Text(
                            'Clear ${filter.filterCount}',
                            style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: _kOrange),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFEEF2F8)),
        ],
      ),
    );
  }
}

// ── Plain filter chip ─────────────────────────────────────────────────────────
class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.icon,
    required this.onTap,
    required this.isActive,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: isActive ? _kOrangeSoft : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive ? _kOrange : const Color(0xFFDDE6F8),
            width: 1.2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: 13,
                color: isActive ? _kOrange : const Color(0xFF6B7A99)),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isActive ? _kOrange : const Color(0xFF3B3B3B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── AI Filter chip ────────────────────────────────────────────────────────────
class _AiFilterChip extends StatelessWidget {
  const _AiFilterChip({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(1.5),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFF8C42), Color(0xFF9B59B6), Color(0xFF3498DB)],
          ),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.auto_awesome, size: 13, color: Color(0xFF9B59B6)),
              SizedBox(width: 5),
              Text('AI Filters',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF3B3B3B))),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Dropdown chip ─────────────────────────────────────────────────────────────
class _DropdownChip<T> extends StatelessWidget {
  const _DropdownChip({
    required this.label,
    required this.isActive,
    required this.items,
    required this.labelOf,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool isActive;
  final List<T> items;
  final String Function(T) labelOf;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        builder: (_) => _PickerSheet<T>(
          title: label,
          items: items,
          labelOf: labelOf,
          selected: selected,
          onSelected: (v) {
            Navigator.pop(context);
            onSelected(v);
          },
        ),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: isActive ? _kOrangeSoft : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive ? _kOrange : const Color(0xFFDDE6F8),
            width: 1.2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label,
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isActive ? _kOrange : const Color(0xFF3B3B3B))),
            const SizedBox(width: 4),
            Icon(Icons.keyboard_arrow_down_rounded,
                size: 15,
                color: isActive ? _kOrange : const Color(0xFF6B7A99)),
          ],
        ),
      ),
    );
  }
}

// ── Generic picker sheet ──────────────────────────────────────────────────────
class _PickerSheet<T> extends StatelessWidget {
  const _PickerSheet({
    required this.title,
    required this.items,
    required this.labelOf,
    required this.selected,
    required this.onSelected,
  });

  final String title;
  final List<T> items;
  final String Function(T) labelOf;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: const Color(0xFFDDE3EE),
                  borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(title,
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A2340))),
            ),
          ),
          const SizedBox(height: 8),
          for (final item in items)
            ListTile(
              dense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 20),
              leading: Icon(
                  item == selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: _kOrange,
                  size: 20),
              title: Text(labelOf(item),
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: item == selected
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: item == selected
                          ? _kOrange
                          : const Color(0xFF1A2340))),
              onTap: () => onSelected(item),
            ),
        ],
      ),
    );
  }
}

// ── Class picker sheet ────────────────────────────────────────────────────────
class _ClassPickerSheet extends StatefulWidget {
  const _ClassPickerSheet(
      {required this.selected, required this.onApply});
  final Set<String> selected;
  final ValueChanged<Set<String>> onApply;

  @override
  State<_ClassPickerSheet> createState() => _ClassPickerSheetState();
}

class _ClassPickerSheetState extends State<_ClassPickerSheet> {
  late Set<String> _sel;
  static const _classes = ['1A', '2A', '3A', '3E', 'CC', 'SL', '2S', 'EC'];

  @override
  void initState() {
    super.initState();
    _sel = Set.from(widget.selected);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: const Color(0xFFDDE3EE),
                  borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                const Expanded(
                    child: Text('Select Classes',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1A2340)))),
                TextButton(
                    onPressed: () => setState(() => _sel.clear()),
                    child: const Text('Clear',
                        style: TextStyle(fontSize: 13, color: _kOrange))),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _classes.map((cls) {
                final on = _sel.contains(cls);
                return GestureDetector(
                  onTap: () =>
                      setState(() => on ? _sel.remove(cls) : _sel.add(cls)),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 140),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: on ? _kOrangeSoft : const Color(0xFFFFF7F2),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: on ? _kOrange : const Color(0xFFDDE6F8),
                          width: 1.5),
                    ),
                    child: Text(cls,
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: on ? _kOrange : const Color(0xFF6B7A99))),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  widget.onApply(Set.from(_sel));
                },
                style: ElevatedButton.styleFrom(
                    backgroundColor: _kOrange,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10))),
                child: const Text('Apply',
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.white)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Date Strip
// ─────────────────────────────────────────────────────────────────────────────
class _DateStrip extends StatefulWidget {
  const _DateStrip(
      {required this.selectedDate, required this.onDateSelected});
  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateSelected;

  @override
  State<_DateStrip> createState() => _DateStripState();
}

class _DateStripState extends State<_DateStrip> {
  late final ScrollController _sc;
  static const double _itemW = 72.0;
  static const double _itemGap = 6.0;
  late final List<DateTime> _dates;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final t = DateTime(now.year, now.month, now.day);
    final tr = DateTime(widget.selectedDate.year, widget.selectedDate.month,
        widget.selectedDate.day);
    final raw = tr.subtract(const Duration(days: 3));
    final start = raw.isBefore(t) ? t : raw;
    _dates = List.generate(20, (i) => start.add(Duration(days: i)));
    _sc = ScrollController();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _jumpToSelected());
  }

  void _jumpToSelected() {
    if (!mounted || !_sc.hasClients) return;
    final sel = DateTime(widget.selectedDate.year,
        widget.selectedDate.month, widget.selectedDate.day);
    final idx = _dates.indexWhere((d) =>
        d.year == sel.year && d.month == sel.month && d.day == sel.day);
    if (idx < 0) return;
    final screenW = MediaQuery.of(context).size.width - 60;
    final offset =
        (idx * (_itemW + _itemGap) - screenW / 2 + _itemW / 2 + 10)
            .clamp(0.0, double.maxFinite);
    _sc.jumpTo(offset);
  }

  @override
  void didUpdateWidget(covariant _DateStrip old) {
    super.didUpdateWidget(old);
    if (old.selectedDate != widget.selectedDate) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _jumpToSelected());
    }
  }

  @override
  void dispose() {
    _sc.dispose();
    super.dispose();
  }

  void _openCalendar() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _CalendarSheet(
        selectedDate: widget.selectedDate,
        onDateSelected: widget.onDateSelected,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final selNorm = DateTime(widget.selectedDate.year,
        widget.selectedDate.month, widget.selectedDate.day);

    return Container(
      color: Colors.white,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 84,
                  child: ListView.builder(
                    controller: _sc,
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(10, 8, 4, 8),
                    itemCount: _dates.length,
                    itemBuilder: (_, i) {
                      final d = _dates[i];
                      final dNorm = DateTime(d.year, d.month, d.day);
                      final isSel = dNorm == selNorm;
                      final avail = _mockAvail(d);

                      return GestureDetector(
                        onTap: () => widget.onDateSelected(d),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          width: _itemW,
                          margin: const EdgeInsets.only(right: _itemGap),
                          decoration: BoxDecoration(
                            color: isSel ? _kOrange : Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSel
                                  ? _kOrange
                                  : const Color(0xFFEEF2F8),
                              width: 1,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                dayNames[d.weekday - 1],
                                style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
                                    color: isSel
                                        ? Colors.white70
                                        : const Color(0xFF9AA4B5)),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${d.day}',
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: isSel
                                        ? Colors.white
                                        : const Color(0xFF1A2340)),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 4,
                                    height: 4,
                                    margin:
                                        const EdgeInsets.only(right: 2),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isSel
                                          ? Colors.white
                                              .withOpacity(0.85)
                                          : avail.color,
                                    ),
                                  ),
                                  Flexible(
                                    child: Text(
                                      avail.label,
                                      style: TextStyle(
                                          fontSize: 7.5,
                                          fontWeight: FontWeight.w600,
                                          color: isSel
                                              ? Colors.white
                                                  .withOpacity(0.9)
                                              : avail.color),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              InkWell(
                onTap: _openCalendar,
                child: Container(
                  width: 56,
                  height: 84,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(
                        left: BorderSide(color: Color(0xFFEEF2F8))),
                  ),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.calendar_month_outlined,
                          color: _kOrange, size: 20),
                      SizedBox(height: 4),
                      Text('Calendar',
                          style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                              color: _kOrange)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Calendar Sheet
// ─────────────────────────────────────────────────────────────────────────────
class _CalendarSheet extends StatefulWidget {
  const _CalendarSheet(
      {required this.selectedDate, required this.onDateSelected});
  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateSelected;

  @override
  State<_CalendarSheet> createState() => _CalendarSheetState();
}

class _CalendarSheetState extends State<_CalendarSheet> {
  late DateTime _viewMonth;
  late DateTime _tempSelected;

  static const _months = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];
  static const _dayHeaders = [
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'
  ];

  @override
  void initState() {
    super.initState();
    _viewMonth =
        DateTime(widget.selectedDate.year, widget.selectedDate.month);
    _tempSelected = widget.selectedDate;
  }

  List<DateTime?> _buildGrid() {
    final first = DateTime(_viewMonth.year, _viewMonth.month, 1);
    final daysInMonth =
        DateTime(_viewMonth.year, _viewMonth.month + 1, 0).day;
    final startPad = first.weekday - 1;
    final List<DateTime?> grid = [
      ...List.filled(startPad, null),
      for (int i = 1; i <= daysInMonth; i++)
        DateTime(_viewMonth.year, _viewMonth.month, i),
    ];
    while (grid.length % 7 != 0) {
      grid.add(null);
    }
    return grid;
  }

  @override
  Widget build(BuildContext context) {
    final grid = _buildGrid();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final selNorm = DateTime(
        _tempSelected.year, _tempSelected.month, _tempSelected.day);

    return Container(
      decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      padding: EdgeInsets.fromLTRB(
          16, 12, 16, MediaQuery.of(context).padding.bottom + 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: const Color(0xFFDDE3EE),
                    borderRadius: BorderRadius.circular(2))),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _NavBtn(
                  icon: Icons.chevron_left,
                  onTap: () => setState(() => _viewMonth =
                      DateTime(_viewMonth.year, _viewMonth.month - 1))),
              Expanded(
                child: Text(
                  '${_months[_viewMonth.month - 1]} ${_viewMonth.year}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A2340)),
                ),
              ),
              _NavBtn(
                  icon: Icons.chevron_right,
                  onTap: () => setState(() => _viewMonth =
                      DateTime(_viewMonth.year, _viewMonth.month + 1))),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: _dayHeaders
                .map((h) => Expanded(
                      child: Text(h,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF9AA4B5))),
                    ))
                .toList(),
          ),
          const SizedBox(height: 6),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 1.1,
              mainAxisSpacing: 2,
              crossAxisSpacing: 2,
            ),
            itemCount: grid.length,
            itemBuilder: (_, i) {
              final d = grid[i];
              if (d == null) return const SizedBox();
              final dNorm = DateTime(d.year, d.month, d.day);
              final isPast = dNorm.isBefore(today);
              final isSel = dNorm == selNorm;
              final isToday = dNorm == today;
              final avail = _mockAvail(d);

              return GestureDetector(
                onTap: isPast
                    ? null
                    : () => setState(() => _tempSelected = d),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 140),
                  decoration: BoxDecoration(
                    color: isSel ? _kOrange : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    border: isToday && !isSel
                        ? Border.all(color: _kOrange, width: 1)
                        : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${d.day}',
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: isPast
                                ? const Color(0xFFCDD8EE)
                                : isSel
                                    ? Colors.white
                                    : const Color(0xFF1A2340)),
                      ),
                      if (!isPast)
                        Container(
                          width: 4,
                          height: 4,
                          margin: const EdgeInsets.only(top: 2),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSel
                                ? Colors.white.withValues(alpha: 0.8)
                                : avail.color,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              _LegendDot(
                  color: Color(0xFF2E7D32), label: 'Available'),
              SizedBox(width: 14),
              _LegendDot(color: Color(0xFFF57C00), label: 'Few'),
              SizedBox(width: 14),
              _LegendDot(color: Color(0xFFC62828), label: 'Last'),
              SizedBox(width: 14),
              _LegendDot(
                  color: Color(0xFF9AA4B5), label: 'No data'),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                widget.onDateSelected(_tempSelected);
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: _kOrange,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12))),
              child: const Text('Select Date',
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
              width: 7,
              height: 7,
              decoration:
                  BoxDecoration(shape: BoxShape.circle, color: color)),
          const SizedBox(width: 4),
          Text(label,
              style: const TextStyle(
                  fontSize: 11, color: Color(0xFF6B7A99))),
        ],
      );
}

class _NavBtn extends StatelessWidget {
  const _NavBtn({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child:
              Icon(icon, color: const Color(0xFF1A2340), size: 22),
        ),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// Sort Sheet
// ─────────────────────────────────────────────────────────────────────────────
class _SortSheet extends StatelessWidget {
  const _SortSheet({required this.current, required this.onSelected});
  final SortOption current;
  final void Function(SortOption) onSelected;

  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius:
                BorderRadius.vertical(top: Radius.circular(20))),
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: const Color(0xFFDDE3EE),
                    borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 16),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Sort By',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A2340))),
              ),
            ),
            const SizedBox(height: 6),
            for (final opt in SortOption.values)
              ListTile(
                dense: true,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 20),
                leading: Icon(
                    current == opt
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: _kOrange,
                    size: 20),
                title: Text(opt.label,
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: current == opt
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: current == opt
                            ? _kOrange
                            : const Color(0xFF1A2340))),
                onTap: () {
                  Navigator.pop(context);
                  onSelected(opt);
                },
              ),
          ],
        ),
      );
}

// ── Filter Sheet ──────────────────────────────────────────────────────────────
class _FilterSheet extends StatefulWidget {
  const _FilterSheet({
    required this.filter,
    required this.allClasses,
    required this.onApply,
  });
  final _FilterState filter;
  final List<String> allClasses;
  final void Function(_FilterState) onApply;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late Set<String> _sel;

  @override
  void initState() {
    super.initState();
    _sel = Set.from(widget.filter.selectedClasses);
  }

  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius:
                BorderRadius.vertical(top: Radius.circular(20))),
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: const Color(0xFFDDE3EE),
                    borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(children: [
                const Expanded(
                    child: Text('Filter Trains',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1A2340)))),
                TextButton(
                    onPressed: () => setState(() => _sel.clear()),
                    child: const Text('Clear All',
                        style:
                            TextStyle(fontSize: 13, color: _kOrange))),
              ]),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Travel Class',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF6B7A99))),
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: widget.allClasses.map((cls) {
                  final on = _sel.contains(cls);
                  return GestureDetector(
                    onTap: () => setState(() =>
                        on ? _sel.remove(cls) : _sel.add(cls)),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 140),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: on
                            ? _kOrangeSoft
                            : const Color(0xFFFFF7F2),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                            color: on
                                ? _kOrange
                                : const Color(0xFFDDE6F8),
                            width: 1.5),
                      ),
                      child: Text(cls,
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: on
                                  ? _kOrange
                                  : const Color(0xFF6B7A99))),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    widget.onApply(
                        _FilterState(selectedClasses: Set.from(_sel)));
                  },
                  style: ElevatedButton.styleFrom(
                      backgroundColor: _kOrange,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10))),
                  child: const Text('Apply Filters',
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.white)),
                ),
              ),
            ),
          ],
        ),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// Popular Searches
// ─────────────────────────────────────────────────────────────────────────────
class _PopularSearches extends StatelessWidget {
  const _PopularSearches({required this.query});
  final TrainSearchQuery query;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Popular Searches',
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1A2340))),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: kPopularSearches.map((s) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () {
                      final nq = TrainSearchQuery(
                        fromStation: s['from']!,
                        toStation: s['to']!,
                        travelDate: query.travelDate,
                        travelClass: 'ALL',
                        directOnly: false,
                      );
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                TrainResultsScreen(query: nq)),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: const Color(0xFFDDE6F8)),
                        boxShadow: const [
                          BoxShadow(
                              blurRadius: 4,
                              color: Color(0x08000000),
                              offset: Offset(0, 1))
                        ],
                      ),
                      child: Text('${s['from']} → ${s['to']}',
                          style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF3D5087))),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 60),
      child: Column(
        children: [
          Icon(Icons.train_outlined, size: 56, color: Color(0xFFCDD8EE)),
          SizedBox(height: 16),
          Text('No trains found',
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF6B7A99))),
          SizedBox(height: 6),
          Text('Try adjusting your filters',
              style:
                  TextStyle(fontSize: 13, color: Color(0xFF9AA4B5))),
        ],
      ),
    );
  }
}

String _fmtDate(DateTime d) {
  const m = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  const w = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  return '${d.day} ${m[d.month - 1]}, ${w[d.weekday - 1]}';
}












