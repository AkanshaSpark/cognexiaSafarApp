import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'bus_results_filter_state.dart';

class BusResultsFilterScreen extends StatefulWidget {
  final List<Map<String, dynamic>> allBuses;
  final BusResultsFilterState appliedFilter;

  const BusResultsFilterScreen({
    super.key,
    required this.allBuses,
    required this.appliedFilter,
  });

  @override
  State<BusResultsFilterScreen> createState() => _BusResultsFilterScreenState();
}

class _BusResultsFilterScreenState extends State<BusResultsFilterScreen> {
  static const Color _pageBg = Color(0xFFF5F6F8);
  static const Color _cardBg = Color(0xFFFFFFFF);
  static const Color _divider = Color(0xFFE6E6E6);

  late BusResultsFilterState _draft;
  int _activeCategory = 0;

  final TextEditingController _operatorSearch = TextEditingController();
  final TextEditingController _pickupSearch = TextEditingController();
  final TextEditingController _dropSearch = TextEditingController();

  final List<String> _categories = const <String>[
    'TIME & TYPE',
    'BUS OPERATOR',
    'PICK UP POINTS',
    'DROP OFF POINTS',
  ];

  @override
  void initState() {
    super.initState();
    _draft = widget.appliedFilter.copyWith();
  }

  @override
  void dispose() {
    _operatorSearch.dispose();
    _pickupSearch.dispose();
    _dropSearch.dispose();
    super.dispose();
  }

  void _toggleSetItem(
    String value,
    Set<String> source,
    void Function(Set<String>) setter,
  ) {
    final updated = <String>{...source};
    if (updated.contains(value)) {
      updated.remove(value);
    } else {
      updated.add(value);
    }
    setter(updated);
  }

  int get _resultsLeft => _draft.applyAndSort(widget.allBuses).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageBg,
      appBar: AppBar(
        title: const Text(
          'Filter Results',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          TextButton(
            onPressed: () => setState(() => _draft = _draft.resetFilters()),
            child: const Text(
              'RESET',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context, _draft),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppTheme.primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14),
              ),
              child: const Text('APPLY'),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Row(
              children: [_buildCategoryRail(), Expanded(child: _buildPanel())],
            ),
          ),
          Container(
            width: double.infinity,
            color: _cardBg,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Text(
              'Results Left: $_resultsLeft',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryRail() {
    return Container(
      width: 130,
      color: _cardBg,
      child: ListView.builder(
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final active = _activeCategory == index;
          return InkWell(
            onTap: () => setState(() => _activeCategory = index),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(
                    color: active ? AppTheme.primaryColor : Colors.transparent,
                    width: 3,
                  ),
                  bottom: const BorderSide(color: _divider),
                ),
                color:
                    active ? AppTheme.primaryColor.withValues(alpha: 0.08) : _cardBg,
              ),
              child: Text(
                _categories[index],
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPanel() {
    if (_activeCategory == 0) return _buildTimeAndTypePanel();
    if (_activeCategory == 1) {
      return _checklistPanel(
        searchController: _operatorSearch,
        title: 'Bus Operators',
        valuesWithCount: valueCounts(widget.allBuses, 'name'),
        selected: _draft.operators,
        onChanged:
            (set) => setState(() => _draft = _draft.copyWith(operators: set)),
      );
    }
    if (_activeCategory == 2) {
      return _checklistPanel(
        searchController: _pickupSearch,
        title: 'Pick Up Points',
        valuesWithCount: valueCounts(widget.allBuses, 'pickupPoint'),
        selected: _draft.pickupPoints,
        onChanged:
            (set) =>
                setState(() => _draft = _draft.copyWith(pickupPoints: set)),
      );
    }
    return _checklistPanel(
      searchController: _dropSearch,
      title: 'Drop Off Points',
      valuesWithCount: valueCounts(widget.allBuses, 'dropPoint'),
      selected: _draft.dropPoints,
      onChanged:
          (set) => setState(() => _draft = _draft.copyWith(dropPoints: set)),
    );
  }

  Widget _buildTimeAndTypePanel() {
    final seatCounts = valueCounts(widget.allBuses, 'seatType');
    final acCounts = valueCounts(widget.allBuses, 'acType');
    return Container(
      color: _pageBg,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _switchTile(
            title: 'Premium Buses Only',
            value: _draft.premiumOnly,
            onChanged:
                (v) => setState(() => _draft = _draft.copyWith(premiumOnly: v)),
          ),
          const SizedBox(height: 8),
          _switchTile(
            title: 'Buses with mTicket',
            value: _draft.mTicketOnly,
            onChanged:
                (v) => setState(() => _draft = _draft.copyWith(mTicketOnly: v)),
          ),
          const SizedBox(height: 16),
          const Text(
            'Departure Time',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children:
                [
                  'Before 11 AM',
                  '11 AM - 5 PM',
                  '5 PM - 9 PM',
                  'After 9 PM',
                ].map((slot) {
                  final selected = _draft.departureSlots.contains(slot);
                  return FilterChip(
                    selected: selected,
                    onSelected:
                        (_) => setState(
                          () => _toggleSetItem(
                            slot,
                            _draft.departureSlots,
                            (v) => _draft = _draft.copyWith(departureSlots: v),
                          ),
                        ),
                    label: Text(slot, style: const TextStyle(fontSize: 12)),
                  );
                }).toList(),
          ),
          const SizedBox(height: 16),
          const Text(
            'Bus Seating Type',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          _simpleCheckbox(
            'Seater',
            seatCounts['Seater'] ?? 0,
            _draft.seatTypes.contains('Seater'),
            () => setState(
              () => _toggleSetItem(
                'Seater',
                _draft.seatTypes,
                (v) => _draft = _draft.copyWith(seatTypes: v),
              ),
            ),
          ),
          _simpleCheckbox(
            'Sleeper',
            seatCounts['Sleeper'] ?? 0,
            _draft.seatTypes.contains('Sleeper'),
            () => setState(
              () => _toggleSetItem(
                'Sleeper',
                _draft.seatTypes,
                (v) => _draft = _draft.copyWith(seatTypes: v),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Air Conditioning',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          _simpleCheckbox(
            'Air-Conditioned',
            acCounts['Air-Conditioned'] ?? 0,
            _draft.acTypes.contains('Air-Conditioned'),
            () => setState(
              () => _toggleSetItem(
                'Air-Conditioned',
                _draft.acTypes,
                (v) => _draft = _draft.copyWith(acTypes: v),
              ),
            ),
          ),
          _simpleCheckbox(
            'Non Air-Conditioned',
            acCounts['Non Air-Conditioned'] ?? 0,
            _draft.acTypes.contains('Non Air-Conditioned'),
            () => setState(
              () => _toggleSetItem(
                'Non Air-Conditioned',
                _draft.acTypes,
                (v) => _draft = _draft.copyWith(acTypes: v),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _switchTile({
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppTheme.primaryColor,
          ),
        ],
      ),
    );
  }

  Widget _checklistPanel({
    required TextEditingController searchController,
    required String title,
    required Map<String, int> valuesWithCount,
    required Set<String> selected,
    required ValueChanged<Set<String>> onChanged,
  }) {
    final entries =
        valuesWithCount.entries.toList()
          ..sort((a, b) => a.key.compareTo(b.key));
    final query = searchController.text.trim().toLowerCase();
    final filtered =
        entries
            .where((e) => query.isEmpty || e.key.toLowerCase().contains(query))
            .toList();

    final allVisibleSelected =
        filtered.isNotEmpty &&
        filtered.every((entry) => selected.contains(entry.key));

    return Container(
      color: _pageBg,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Start Typing...',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: _cardBg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: _divider),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: _divider),
                ),
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: _cardBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: CheckboxListTile(
              value: allVisibleSelected,
              onChanged: (checked) {
                final updated = <String>{...selected};
                if (checked == true) {
                  for (final item in filtered) {
                    updated.add(item.key);
                  }
                } else {
                  for (final item in filtered) {
                    updated.remove(item.key);
                  }
                }
                onChanged(updated);
              },
              title: Text(
                'Select All',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
              ),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: _cardBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListView.separated(
                itemCount: filtered.length,
                separatorBuilder:
                    (_, __) => const Divider(height: 1, color: _divider),
                itemBuilder: (context, index) {
                  final row = filtered[index];
                  final checked = selected.contains(row.key);
                  return CheckboxListTile(
                    value: checked,
                    onChanged: (_) {
                      final updated = <String>{...selected};
                      if (checked) {
                        updated.remove(row.key);
                      } else {
                        updated.add(row.key);
                      }
                      onChanged(updated);
                    },
                    title: Text(
                      row.key,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    secondary: Text(
                      '(${row.value})',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    controlAffinity: ListTileControlAffinity.leading,
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontSize: 12)),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _simpleCheckbox(
    String label,
    int count,
    bool selected,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Checkbox(value: selected, onChanged: (_) => onTap()),
            Expanded(
              child: Text(
                '$label ($count)',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
