import 'package:flutter/material.dart';

const _kBg = Color(0xFFFFF6F0);
const _kOrange = Color(0xFFFF8C42);

class TrainCoachPositionScreen extends StatefulWidget {
  const TrainCoachPositionScreen({super.key});

  @override
  State<TrainCoachPositionScreen> createState() => _CoachPositionScreenState();
}

class _CoachPositionScreenState extends State<TrainCoachPositionScreen> {
  final _ctrl = TextEditingController();
  bool _searched = false;
  bool _focused = false;
  final _recent = ['12951 - Mumbai Rajdhani', '12055 - Ddn Jan Shatabdi'];

  final _coaches = [
    {'label': 'Engine', 'type': 'engine'},
    {'label': 'GS', 'type': 'general'},
    {'label': 'B1', 'type': 'sleeper'},
    {'label': 'B2', 'type': 'sleeper'},
    {'label': 'B3', 'type': 'sleeper'},
    {'label': 'S1', 'type': 'ac3'},
    {'label': 'S2', 'type': 'ac3'},
    {'label': 'A1', 'type': 'ac2'},
    {'label': 'A2', 'type': 'ac2'},
    {'label': 'H1', 'type': 'ac1'},
    {'label': 'PC', 'type': 'pantry'},
    {'label': 'GS', 'type': 'general'},
    {'label': 'Guard', 'type': 'guard'},
  ];

  void _search() {
    if (_ctrl.text.trim().isEmpty) return;
    setState(() => _searched = true);
    FocusScope.of(context).unfocus();
  }

  Color _coachColor(String type) {
    switch (type) {
      case 'engine':
        return const Color(0xFF1A2340);
      case 'general':
        return const Color(0xFF6B7A99);
      case 'sleeper':
        return const Color(0xFF2196F3);
      case 'ac3':
        return const Color(0xFF4CAF50);
      case 'ac2':
        return const Color(0xFF9C27B0);
      case 'ac1':
        return _kOrange;
      case 'pantry':
        return const Color(0xFFFF5722);
      case 'guard':
        return const Color(0xFF607D8B);
      default:
        return const Color(0xFF9AA4B5);
    }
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
          'Coach Position',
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
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF1E8),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.view_in_ar_outlined,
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
                          'Find coach layout for your train',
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
                      hintStyle: TextStyle(
                          fontSize: 16,
                          color: Color(0xFFCCCCCC),
                          fontWeight: FontWeight.w400),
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

          // ── Coach Layout Result ─────────────────────────────────────────
          if (_searched) ...[
            Container(
              padding: const EdgeInsets.all(18),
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      const Icon(Icons.train_rounded,
                          color: _kOrange, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _ctrl.text,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1A2340),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Coach composition  Engine → Guard',
                    style: TextStyle(fontSize: 11, color: Color(0xFF9AA4B5)),
                  ),
                  const SizedBox(height: 16),

                  // Scrollable coach row
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _coaches.map((c) {
                        final color = _coachColor(c['type']!);
                        return Container(
                          margin: const EdgeInsets.only(right: 6),
                          child: Column(
                            children: [
                              Container(
                                width: 52,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: color.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                      color: color.withValues(alpha: 0.6),
                                      width: 1.5),
                                ),
                                child: Center(
                                  child: Text(
                                    c['label']!,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: color,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Legend
                  const Text(
                    'LEGEND',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: _kOrange,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      _LegendItem(
                          color: const Color(0xFF2196F3), label: 'Sleeper'),
                      _LegendItem(
                          color: const Color(0xFF4CAF50), label: 'AC 3 Tier'),
                      _LegendItem(
                          color: const Color(0xFF9C27B0), label: 'AC 2 Tier'),
                      _LegendItem(color: _kOrange, label: 'AC 1st'),
                      _LegendItem(
                          color: const Color(0xFF6B7A99), label: 'General'),
                      _LegendItem(
                          color: const Color(0xFFFF5722), label: 'Pantry'),
                    ],
                  ),
                ],
              ),
            ),
          ],

          // ── Recent Searches ──────────────────────────────────────────────
          if (!_searched && _recent.isNotEmpty) ...[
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
                children: _recent.asMap().entries.map((e) {
                  final isLast = e.key == _recent.length - 1;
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

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.2),
            border: Border.all(color: color, width: 1.5),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 5),
        Text(label,
            style: const TextStyle(fontSize: 11, color: Color(0xFF6B7A99))),
      ],
    );
  }
}