import 'package:flutter/material.dart';

import 'bus_going_to_picker_screen.dart';
import 'bus_leaving_from_picker_screen.dart';
import '../theme/app_theme.dart';

class BusSearchScreen extends StatefulWidget {
  const BusSearchScreen({super.key});

  @override
  State<BusSearchScreen> createState() => _BusSearchScreenState();
}

class _BusSearchScreenState extends State<BusSearchScreen> {
  static const Color _pageBg = Color(0xFFF5F6F8);
  static const Color _cardBg = Color(0xFFFFFFFF);
  static const Color _divider = Color(0xFFE6E6E6);

  String? _fromCity;
  String? _toCity;
  DateTime? _selectedDate;
  int _seatCount = 1;
  bool _premiumOnly = false;
  bool _isSearching = false;

  String _formatDate(DateTime date) {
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

  DateTime _onlyDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  Future<void> _openFromPicker() async {
    final selected = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const BusLeavingFromPickerScreen()),
    );
    if (selected != null && mounted) {
      setState(() => _fromCity = selected);
    }
  }

  Future<void> _openToPicker() async {
    final selected = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const BusGoingToPickerScreen()),
    );
    if (selected != null && mounted) {
      setState(() => _toCity = selected);
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now.add(const Duration(days: 1)),
      firstDate: _onlyDate(now),
      lastDate: _onlyDate(now.add(const Duration(days: 365))),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppTheme.primaryColor,
              onPrimary: Colors.white,
              surface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = _onlyDate(picked));
    }
  }

  Map<String, dynamic> _buildPayloadModel() {
    final date = _selectedDate ?? _onlyDate(DateTime.now().add(const Duration(days: 1)));
    return <String, dynamic>{
      'originName': (_fromCity ?? '').trim(),
      'destinationName': (_toCity ?? '').trim(),
      'journeyDate': _formatDate(date),
      'seatCount': _seatCount.clamp(1, 6),
      'premiumOnly': _premiumOnly,
    };
  }

  bool _validateSearch() {
    if (_fromCity == null || _fromCity!.trim().isEmpty) {
      _showMessage('Please select Leaving From city');
      return false;
    }
    if (_toCity == null || _toCity!.trim().isEmpty) {
      _showMessage('Please select Going To city');
      return false;
    }
    if (_fromCity!.trim().toLowerCase() == _toCity!.trim().toLowerCase()) {
      _showMessage('Leaving From and Going To cannot be same');
      return false;
    }
    if (_selectedDate == null) {
      _showMessage('Please select departure date');
      return false;
    }
    return true;
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _onFindBuses() async {
    if (!_validateSearch()) return;

    setState(() => _isSearching = true);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _BusSearchLoadingModal(),
    );

    await Future.delayed(const Duration(milliseconds: 1400));
    if (!mounted) return;
    Navigator.of(context, rootNavigator: true).pop();
    setState(() => _isSearching = false);

    final payload = _buildPayloadModel();
    Navigator.pushNamed(context, '/bus-list', arguments: payload);
  }

  @override
  Widget build(BuildContext context) {
    final tomorrow = _onlyDate(DateTime.now().add(const Duration(days: 1)));
    final dayAfter = _onlyDate(DateTime.now().add(const Duration(days: 2)));

    return Scaffold(
      backgroundColor: _pageBg,
      appBar: AppBar(
        title: const Text(
          'Book a Bus',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _cardBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Plan Your Journey',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 16),
                  _cityField(
                    label: 'Leaving From',
                    value: _fromCity,
                    onTap: _openFromPicker,
                    icon: Icons.trip_origin_rounded,
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          final temp = _fromCity;
                          _fromCity = _toCity;
                          _toCity = temp;
                        });
                      },
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withValues(alpha: 0.08),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.swap_vert_rounded,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _cityField(
                    label: 'Going To',
                    value: _toCity,
                    onTap: _openToPicker,
                    icon: Icons.location_on_outlined,
                  ),
                  const SizedBox(height: 16),
                  _dateField(),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _quickDateChip('TOMORROW', tomorrow),
                      _quickDateChip('DAY AFTER', dayAfter),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Seats Required',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: _divider),
                        ),
                        child: DropdownButton<int>(
                          value: _seatCount,
                          underline: const SizedBox.shrink(),
                          items: const [1, 2, 3, 4, 5, 6]
                              .map(
                                (count) => DropdownMenuItem<int>(
                                  value: count,
                                  child: Text('$count'),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _seatCount = value);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Divider(color: _divider, height: 1),
                  const SizedBox(height: 12),
                  CheckboxListTile(
                    value: _premiumOnly,
                    onChanged: (value) =>
                        setState(() => _premiumOnly = value ?? false),
                    title: const Text(
                      'Premium Buses Only',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
                    ),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                    visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _isSearching ? null : _onFindBuses,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'FIND BUSES',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cityField({
    required String label,
    required String? value,
    required VoidCallback onTap,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _divider),
            ),
            child: Row(
              children: [
                Icon(icon, color: AppTheme.primaryColor, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    value ?? 'Select city',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: value == null ? Colors.grey.shade600 : Colors.black87,
                    ),
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _dateField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Departure Date',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: _pickDate,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _divider),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_month_outlined, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _selectedDate != null
                        ? _formatDate(_selectedDate!)
                        : 'Select departure date',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: _selectedDate == null
                          ? Colors.grey.shade600
                          : Colors.black87,
                    ),
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _quickDateChip(String label, DateTime date) {
    final isSelected =
        _selectedDate != null && _onlyDate(_selectedDate!) == _onlyDate(date);

    return InkWell(
      onTap: () => setState(() => _selectedDate = _onlyDate(date)),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? AppTheme.primaryColor : _divider,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: isSelected ? Colors.white : Colors.black87,
          ),
        ),
      ),
    );
  }
}

class _BusSearchLoadingModal extends StatelessWidget {
  const _BusSearchLoadingModal();

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 40),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(strokeWidth: 2.8),
              ),
              SizedBox(height: 12),
              Text(
                'Searching buses...',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
