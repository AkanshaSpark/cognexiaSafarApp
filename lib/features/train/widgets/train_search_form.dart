import 'package:flutter/material.dart';

class TrainSearchForm extends StatefulWidget {
  const TrainSearchForm({
    super.key,
    required this.fromCode,
    required this.fromCity,
    required this.toCode,
    required this.toCity,
    required this.travelDate,
    required this.selectedClass,
    required this.onFromChanged,
    required this.onToChanged,
    required this.onSwap,
    required this.onDateChanged,
    required this.onClassChanged,
    required this.onSearch,
  });

  final String fromCode;
  final String fromCity;
  final String toCode;
  final String toCity;
  final DateTime travelDate;
  final String selectedClass;
  final void Function(String code, String city) onFromChanged;
  final void Function(String code, String city) onToChanged;
  final VoidCallback onSwap;
  final ValueChanged<DateTime> onDateChanged;
  final ValueChanged<String> onClassChanged;
  final VoidCallback onSearch;

  @override
  State<TrainSearchForm> createState() => _TrainSearchFormState();
}

class _TrainSearchFormState extends State<TrainSearchForm> {
  final List<String> _classes = [
    'ALL',
    'SL',
    '3A',
    '2A',
    '1A',
    'CC',
    'EC',
    '2S',
  ];

  String _formatDate(DateTime date) {
    const months = [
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
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return '${date.day} ${months[date.month - 1]}, ${days[date.weekday - 1]}';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: widget.travelDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 120)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: Color(0xFFF5821F),
            onPrimary: Colors.white,
            surface: Colors.white,
            onSurface: Color(0xFF1A1A2E),
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) widget.onDateChanged(picked);
  }

  void _showStationPicker({required bool isFrom}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _StationPickerSheet(
        title: isFrom ? 'From Station' : 'To Station',
        onSelected: (code, city) => isFrom
            ? widget.onFromChanged(code, city)
            : widget.onToChanged(code, city),
      ),
    );
  }

  void _showClassPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'Select Class',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A2E),
                ),
              ),
            ),
            const SizedBox(height: 16),
            ..._classes.map((cls) => ListTile(
                  title: Text(cls),
                  trailing: widget.selectedClass == cls
                      ? const Icon(Icons.check, color: Color(0xFFF5821F))
                      : null,
                  onTap: () {
                    widget.onClassChanged(cls);
                    Navigator.pop(context);
                  },
                )),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE0E0E0), width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // ── From / Swap / To ───────────────────────────────────────────
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // From
                Expanded(
                  child: GestureDetector(
                    onTap: () => _showStationPicker(isFrom: true),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('From',
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey[500])),
                        const SizedBox(height: 4),
                        Text(widget.fromCode,
                            style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1A1A2E))),
                        Text(widget.fromCity,
                            style: TextStyle(
                                fontSize: 13, color: Colors.grey[600])),
                      ],
                    ),
                  ),
                ),

                // Swap
                GestureDetector(
                  onTap: widget.onSwap,
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: const Color(0xFFF5821F), width: 1.5),
                    ),
                    child: const Icon(Icons.swap_horiz,
                        color: Color(0xFFF5821F), size: 20),
                  ),
                ),

                // To
                Expanded(
                  child: GestureDetector(
                    onTap: () => _showStationPicker(isFrom: false),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('To',
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey[500])),
                        const SizedBox(height: 4),
                        Text(widget.toCode,
                            style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1A1A2E))),
                        Text(widget.toCity,
                            style: TextStyle(
                                fontSize: 13, color: Colors.grey[600])),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),
            const Divider(height: 1, color: Color(0xFFEEEEEE)),
            const SizedBox(height: 20),

            // ── Date / Class ───────────────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: _pickDate,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Journey Date',
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey[500])),
                        const SizedBox(height: 4),
                        Text(_formatDate(widget.travelDate),
                            style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1A1A2E))),
                      ],
                    ),
                  ),
                ),
                Container(width: 1, height: 40, color: const Color(0xFFEEEEEE)),
                Expanded(
                  child: GestureDetector(
                    onTap: _showClassPicker,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Class',
                              style: TextStyle(
                                  fontSize: 12, color: Colors.grey[500])),
                          const SizedBox(height: 4),
                          Text(widget.selectedClass,
                              style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF1A1A2E))),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // ── Search Button ──────────────────────────────────────────────
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: widget.onSearch,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF5821F),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: const Text(
                  'Search Trains',
                  style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Station Picker Bottom Sheet ─────────────────────────────────────────────

class _StationPickerSheet extends StatefulWidget {
  final String title;
  final void Function(String code, String city) onSelected;

  const _StationPickerSheet({required this.title, required this.onSelected});

  @override
  State<_StationPickerSheet> createState() => _StationPickerSheetState();
}

class _StationPickerSheetState extends State<_StationPickerSheet> {
  final _ctrl = TextEditingController();

  final List<Map<String, String>> _all = const [
    {'code': 'NDLS', 'name': 'New Delhi'},
    {'code': 'BCT', 'name': 'Mumbai Central'},
    {'code': 'CSMT', 'name': 'Mumbai CST'},
    {'code': 'MAS', 'name': 'Chennai Central'},
    {'code': 'HWH', 'name': 'Howrah Junction'},
    {'code': 'SDAH', 'name': 'Sealdah'},
    {'code': 'BLR', 'name': 'Bengaluru City'},
    {'code': 'YPR', 'name': 'Yesvantpur Junction'},
    {'code': 'SC', 'name': 'Secunderabad'},
    {'code': 'HYB', 'name': 'Hyderabad Deccan'},
    {'code': 'ADI', 'name': 'Ahmedabad Junction'},
    {'code': 'GIMB', 'name': 'Gandhidham Junction'},
    {'code': 'PUNE', 'name': 'Pune Junction'},
    {'code': 'JP', 'name': 'Jaipur Junction'},
    {'code': 'JU', 'name': 'Jodhpur Junction'},
    {'code': 'LKO', 'name': 'Lucknow'},
    {'code': 'CNB', 'name': 'Kanpur Central'},
    {'code': 'PNBE', 'name': 'Patna Junction'},
    {'code': 'GAYA', 'name': 'Gaya Junction'},
    {'code': 'BBS', 'name': 'Bhubaneswar'},
    {'code': 'CTC', 'name': 'Cuttack'},
    {'code': 'RNC', 'name': 'Ranchi Junction'},
    {'code': 'TATA', 'name': 'Tatanagar Junction'},
    {'code': 'BPL', 'name': 'Bhopal Junction'},
    {'code': 'JBP', 'name': 'Jabalpur'},
    {'code': 'NGP', 'name': 'Nagpur Junction'},
    {'code': 'SUR', 'name': 'Solapur'},
    {'code': 'KYN', 'name': 'Kalyan Junction'},
    {'code': 'DLI', 'name': 'Old Delhi'},
    {'code': 'ANVT', 'name': 'Anand Vihar Terminal'},
    {'code': 'GZB', 'name': 'Ghaziabad'},
    {'code': 'FDB', 'name': 'Faridabad'},
    {'code': 'MTJ', 'name': 'Mathura Junction'},
    {'code': 'AGC', 'name': 'Agra Cantt'},
    {'code': 'ALD', 'name': 'Prayagraj Junction'},
    {'code': 'BSB', 'name': 'Varanasi Junction'},
    {'code': 'GKP', 'name': 'Gorakhpur Junction'},
    {'code': 'ASR', 'name': 'Amritsar Junction'},
    {'code': 'LDH', 'name': 'Ludhiana Junction'},
    {'code': 'CDG', 'name': 'Chandigarh'},
    {'code': 'UDZ', 'name': 'Udaipur City'},
    {'code': 'AII', 'name': 'Ajmer Junction'},
    {'code': 'BKN', 'name': 'Bikaner Junction'},
    {'code': 'SGNR', 'name': 'Shri Ganganagar'},
  ];

  late List<Map<String, String>> _filtered;

  @override
  void initState() {
    super.initState();
    _filtered = _all;
  }

  void _filter(String q) => setState(() {
        _filtered = q.isEmpty
            ? _all
            : _all
                .where((s) =>
                    s['code']!.toLowerCase().contains(q.toLowerCase()) ||
                    s['name']!.toLowerCase().contains(q.toLowerCase()))
                .toList();
      });

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (_, sc) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2)),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.title,
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A1A2E))),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _ctrl,
                    autofocus: true,
                    onChanged: _filter,
                    decoration: InputDecoration(
                      hintText: 'Search station...',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: const Color(0xFFF5F5F5),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: sc,
                itemCount: _filtered.length,
                itemBuilder: (_, i) {
                  final s = _filtered[i];
                  return ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF3E9),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.train,
                          color: Color(0xFFF5821F), size: 18),
                    ),
                    title: Text(s['code']!,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A1A2E))),
                    subtitle: Text(s['name']!),
                    onTap: () {
                      widget.onSelected(s['code']!, s['name']!);
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
