import 'package:flutter/material.dart';

// ── Faint orange background matching the app theme ───────────────────────────
const _kBg = Color(0xFFFFF6F0);
const _kOrange = Color(0xFFFF8C42);

class TrainAvailabilityScreen extends StatefulWidget {
  const TrainAvailabilityScreen({super.key});

  @override
  State<TrainAvailabilityScreen> createState() =>
      _TrainAvailabilityScreenState();
}

class _TrainAvailabilityScreenState extends State<TrainAvailabilityScreen> {
  final _trainCtrl = TextEditingController();
  DateTime _date = DateTime.now();
  String? _boardingStation;
  bool _searched = false;

  final _stations = [
    'New Delhi (NDLS)',
    'Mumbai Central (BCT)',
    'Howrah Jn (HWH)',
    'Chennai Central (MAS)',
    'Bengaluru (SBC)',
    'Pune Jn (PUNE)'
  ];

  final _classes = [
    {'class': 'SL', 'name': 'Sleeper', 'available': '42', 'fare': '₹455'},
    {'class': '3A', 'name': 'AC 3 Tier', 'available': '18', 'fare': '₹1,255'},
    {'class': '2A', 'name': 'AC 2 Tier', 'available': '6', 'fare': '₹1,855'},
    {'class': '1A', 'name': 'First Class AC', 'available': '2', 'fare': '₹3,120'},
    {'class': 'GN', 'name': 'General', 'available': 'Available', 'fare': '₹235'},
  ];

  String _fmtDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}-${d.month.toString().padLeft(2, '0')}-${d.year}';

  Future<void> _pickDate() async {
    final p = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 120)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
              primary: _kOrange, onPrimary: Colors.white),
        ),
        child: child!,
      ),
    );
    if (p != null) setState(() => _date = p);
  }

  void _search() {
    if (_trainCtrl.text.trim().isEmpty) return;
    setState(() => _searched = true);
    FocusScope.of(context).unfocus();
  }

  @override
  void dispose() {
    _trainCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg, // ← faint orange
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1A1A2E), size: 22),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: const Text(
          'Train Availability',
          style: TextStyle(
            color: Color(0xFF1A2340),
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Form Card ──────────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFFFE0CC)),
              boxShadow: const [
                BoxShadow(
                    color: Color(0x0AFF8C42),
                    blurRadius: 8,
                    offset: Offset(0, 2))
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Train input
                Row(
                  children: [
                    const Icon(Icons.train_outlined,
                        color: Color(0xFF9AA4B5), size: 22),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _trainCtrl,
                        decoration: const InputDecoration(
                          hintText: 'Train Name/Number*',
                          hintStyle: TextStyle(color: Color(0xFF9AA4B5)),
                          border: UnderlineInputBorder(
                            borderSide: BorderSide(color: Color(0xFFDDE6F8)),
                          ),
                          enabledBorder: UnderlineInputBorder(
                            borderSide: BorderSide(color: Color(0xFFDDE6F8)),
                          ),
                          focusedBorder: UnderlineInputBorder(
                            borderSide:
                                BorderSide(color: _kOrange, width: 2),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Journey Date
                GestureDetector(
                  onTap: _pickDate,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Journey Date*',
                        style: TextStyle(
                            fontSize: 12, color: Color(0xFF9AA4B5)),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.calendar_today_outlined,
                              color: Color(0xFF9AA4B5), size: 18),
                          const SizedBox(width: 8),
                          Text(
                            _fmtDate(_date),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1A2340),
                            ),
                          ),
                        ],
                      ),
                      const Divider(),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Boarding Station
                DropdownButtonFormField<String>(
                  initialValue: _boardingStation,
                  decoration: InputDecoration(
                    hintText: 'Boarding Station*',
                    hintStyle: const TextStyle(color: Color(0xFF9AA4B5)),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide:
                            const BorderSide(color: Color(0xFFDDE6F8))),
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide:
                            const BorderSide(color: Color(0xFFDDE6F8))),
                    focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide:
                            const BorderSide(color: _kOrange, width: 2)),
                  ),
                  items: _stations
                      .map((s) => DropdownMenuItem(
                          value: s,
                          child: Text(s,
                              style: const TextStyle(fontSize: 13))))
                      .toList(),
                  onChanged: (v) => setState(() => _boardingStation = v),
                ),
                const SizedBox(height: 20),

                // Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _search,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _kOrange,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: const Text(
                      'GET TRAIN CHART',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Results ────────────────────────────────────────────────────
          if (_searched) ...[
            const SizedBox(height: 16),
            const Text(
              'Available Classes',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A2340),
              ),
            ),
            const SizedBox(height: 10),
            ..._classes.map((c) => _ClassCard(data: c)),
          ],
        ],
      ),
    );
  }
}

class _ClassCard extends StatelessWidget {
  const _ClassCard({required this.data});
  final Map<String, String> data;

  @override
  Widget build(BuildContext context) {
    final avail = int.tryParse(data['available']!);
    final color = avail == null
        ? const Color(0xFF4CAF50)
        : avail > 10
            ? const Color(0xFF4CAF50)
            : avail > 0
                ? _kOrange
                : const Color(0xFFFF4D4D);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFFE0CC)),
        boxShadow: const [
          BoxShadow(
              color: Color(0x0AFF8C42),
              blurRadius: 6,
              offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF1E8),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                data['class']!,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  color: _kOrange,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data['name']!,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A2340),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Fare: ${data['fare']}',
                  style: const TextStyle(
                      fontSize: 11, color: Color(0xFF9AA4B5)),
                ),
              ],
            ),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '${data['available']} Seats',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}