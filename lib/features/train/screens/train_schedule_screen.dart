import 'package:flutter/material.dart';

const _kBg = Color(0xFFFFF6F0);
const _kOrange = Color(0xFFFF8C42);

class TrainScheduleScreen extends StatefulWidget {
  const TrainScheduleScreen({super.key});

  @override
  State<TrainScheduleScreen> createState() => _TrainScheduleScreenState();
}

class _TrainScheduleScreenState extends State<TrainScheduleScreen> {
  final _ctrl = TextEditingController();
  bool _searched = false;
  bool _focused = false;

  final List<String> _recentSearches = [
    '12951 - Mumbai Rajdhani',
    '12301 - Howrah Rajdhani',
  ];

  final List<Map<String, String>> _allTrains = [
    {
      'number': '12951',
      'name': 'Mumbai Rajdhani',
      'from': 'New Delhi (NDLS)',
      'to': 'Mumbai Central (BCT)',
      'days': 'Daily',
      'dep': '16:25',
      'arr': '08:15',
      'duration': '15h 50m',
    },
    {
      'number': '12301',
      'name': 'Howrah Rajdhani',
      'from': 'New Delhi (NDLS)',
      'to': 'Howrah Jn (HWH)',
      'days': 'Daily',
      'dep': '17:00',
      'arr': '09:55',
      'duration': '16h 55m',
    },
    {
      'number': '12259',
      'name': 'Sealdah Duronto',
      'from': 'New Delhi (NDLS)',
      'to': 'Sealdah (SDAH)',
      'days': 'Mon, Wed, Fri',
      'dep': '20:35',
      'arr': '13:15',
      'duration': '16h 40m',
    },
    {
      'number': '22691',
      'name': 'Rajdhani Express',
      'from': 'New Delhi (NDLS)',
      'to': 'KSR Bengaluru (SBC)',
      'days': 'Tue, Thu, Sat',
      'dep': '20:00',
      'arr': '05:55',
      'duration': '33h 55m',
    },
  ];

  List<Map<String, String>> _results = [];

  void _search() {
    final q = _ctrl.text.trim();
    if (q.isEmpty) return;

    setState(() {
      _searched = true;
      _results = _allTrains.where((t) {
        final number = t['number'] ?? '';
        final name = t['name'] ?? '';
        return number.contains(q) ||
            name.toLowerCase().contains(q.toLowerCase());
      }).toList();

      final formatted = q.toUpperCase();
      if (!_recentSearches.contains(formatted)) {
        _recentSearches.insert(0, formatted);
      }
    });

    FocusScope.of(context).unfocus();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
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
          'Train Route and Schedule',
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
          // ── Search Card ─────────────────────────────────────────────────
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: _focused
                    ? _kOrange.withValues(alpha: 0.5)
                    : const Color(0xFFFFE0CC),
                width: _focused ? 1.5 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: _focused
                      ? _kOrange.withValues(alpha: 0.12)
                      : const Color(0x0AFF8C42),
                  blurRadius: _focused ? 16 : 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon + label
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF1E8),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.alt_route_rounded,
                          color: _kOrange, size: 22),
                    ),
                    const SizedBox(width: 12),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'TRAIN NAME / NUMBER',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF9AA4B5),
                            letterSpacing: 1.2,
                          ),
                        ),
                        Text(
                          'Search to view schedule & route',
                          style: TextStyle(
                              fontSize: 11, color: Color(0xFFBBBBBB)),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                Focus(
                  onFocusChange: (f) => setState(() => _focused = f),
                  child: TextField(
                    controller: _ctrl,
                    onSubmitted: (_) => _search(),
                    onChanged: (_) {
                      if (_searched) setState(() => _searched = false);
                    },
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1A2340),
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Tap to enter Train Name/Number',
                      hintStyle:
                          TextStyle(fontSize: 16, color: Color(0xFFCCCCCC)),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                const Divider(height: 24, color: Color(0xFFEEEEEE)),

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
                      'SEARCH',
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

          const SizedBox(height: 16),

          // ── Results ─────────────────────────────────────────────────────
          if (_searched && _results.isNotEmpty)
            ..._results.map((t) => _TrainScheduleCard(train: t)),

          if (_searched && _results.isEmpty)
            Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFFFE0CC)),
              ),
              child: const Center(
                child: Text(
                  'No trains found. Try a different name or number.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF9AA4B5), fontSize: 13),
                ),
              ),
            ),

          // ── Recent Searches ──────────────────────────────────────────────
          if (!_searched && _recentSearches.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.only(left: 4, bottom: 10),
              child: Text(
                'RECENT SEARCHES',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: _kOrange,
                  letterSpacing: 1.1,
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFFFE0CC)),
              ),
              child: Column(
                children: _recentSearches.asMap().entries.map((e) {
                  final isLast = e.key == _recentSearches.length - 1;
                  return Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.history,
                            color: Color(0xFF9AA4B5), size: 18),
                        title: Text(
                          e.value,
                          style: const TextStyle(
                              fontSize: 13, color: Color(0xFF1A2340)),
                        ),
                        trailing: const Icon(Icons.north_west,
                            size: 14, color: Color(0xFF9AA4B5)),
                        onTap: () {
                          _ctrl.text = e.value;
                          _search();
                        },
                      ),
                      if (!isLast)
                        const Divider(
                            height: 1,
                            indent: 16,
                            endIndent: 16,
                            color: Color(0xFFF0E8E0)),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Train Schedule Result Card ────────────────────────────────────────────────
class _TrainScheduleCard extends StatelessWidget {
  const _TrainScheduleCard({required this.train});
  final Map<String, String> train;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFFE0CC)),
        boxShadow: const [
          BoxShadow(
              color: Color(0x0AFF8C42),
              blurRadius: 8,
              offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: Color(0xFFFFF1E8),
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Row(
              children: [
                const Icon(Icons.train_rounded, color: _kOrange, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${train['name']} (${train['number']})',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A2340),
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: _kOrange.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    train['days'] ?? '',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: _kOrange,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Journey info
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            train['dep'] ?? '',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1A2340),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            train['from'] ?? '',
                            style: const TextStyle(
                                fontSize: 11, color: Color(0xFF6B7A99)),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      children: [
                        Text(
                          train['duration'] ?? '',
                          style: const TextStyle(
                              fontSize: 11, color: Color(0xFF9AA4B5)),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: List.generate(
                            10,
                            (_) => Container(
                              width: 4,
                              height: 1.5,
                              margin:
                                  const EdgeInsets.symmetric(horizontal: 1),
                              color: const Color(0xFFFFD9BF),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Icon(Icons.arrow_forward,
                            size: 14, color: _kOrange),
                      ],
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            train['arr'] ?? '',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1A2340),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            train['to'] ?? '',
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                                fontSize: 11, color: Color(0xFF6B7A99)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Divider(height: 1, color: Color(0xFFF0E8E0)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _ActionBtn(
                      label: 'View Schedule',
                      icon: Icons.schedule_rounded,
                      onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Full schedule coming soon'))),
                    ),
                    const Spacer(),
                    _ActionBtn(
                      label: 'View Route',
                      icon: Icons.route_rounded,
                      onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Route map coming soon'))),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  const _ActionBtn(
      {required this.label, required this.icon, required this.onTap});
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, size: 14, color: _kOrange),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: _kOrange,
            ),
          ),
        ],
      ),
    );
  }
}